-- M2: banco de questões com versionamento e sorteio por sessão; confirmação de e-mail e recuperação de senha.
-- Evolução aditiva. Notas, tentativas e respostas existentes não são alteradas.
BEGIN;
SET LOCAL search_path = saai, public;

-- ===================== Banco de questões =====================

-- draw_count vazio = todas as questões ativas (avaliações antigas continuam sem sorteio).
ALTER TABLE assessments ADD COLUMN draw_count integer CHECK (draw_count BETWEEN 1 AND 50);
ALTER TABLE assessments ADD COLUMN shuffle_options boolean NOT NULL DEFAULT false;
ALTER TABLE assessments ADD COLUMN updated_at timestamptz NOT NULL DEFAULT now();
CREATE TRIGGER tr_assessments_touch BEFORE UPDATE ON assessments FOR EACH ROW EXECUTE FUNCTION touch_updated_at();
CREATE TRIGGER tr_assessments_audit AFTER INSERT OR UPDATE ON assessments FOR EACH ROW EXECUTE FUNCTION audit_change();

-- Editar uma questão cria uma nova versão; a anterior é arquivada e continua ligada às tentativas antigas.
ALTER TABLE questions ADD COLUMN version integer NOT NULL DEFAULT 1 CHECK (version > 0);
ALTER TABLE questions ADD COLUMN previous_version_id uuid REFERENCES questions(id);
ALTER TABLE questions ADD COLUMN archived boolean NOT NULL DEFAULT false;
ALTER TABLE questions ADD COLUMN explanation varchar(2000);
ALTER TABLE questions ADD COLUMN created_at timestamptz NOT NULL DEFAULT now();
ALTER TABLE questions DROP CONSTRAINT questions_assessment_id_position_key;
CREATE UNIQUE INDEX ux_questions_active_position ON questions(assessment_id, position) WHERE NOT archived;
CREATE UNIQUE INDEX ux_questions_single_successor ON questions(previous_version_id) WHERE previous_version_id IS NOT NULL;
CREATE INDEX ix_questions_active ON questions(assessment_id) WHERE NOT archived;
-- Ordem das alternativas definida pela equipe (linhas antigas usam a ordem anterior, por id).
ALTER TABLE question_options ADD COLUMN position smallint CHECK (position BETWEEN 1 AND 6);

-- O conteúdo de uma questão é imutável: só o arquivamento é permitido, e sem volta.
CREATE FUNCTION protect_question_content() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        RAISE EXCEPTION 'Questões não são apagadas; arquive a questão.' USING ERRCODE = 'P0001';
    END IF;
    IF (NEW.assessment_id, NEW.prompt, NEW.position, NEW.version, NEW.previous_version_id, NEW.explanation, NEW.image_path, NEW.image_alt)
        IS DISTINCT FROM (OLD.assessment_id, OLD.prompt, OLD.position, OLD.version, OLD.previous_version_id, OLD.explanation, OLD.image_path, OLD.image_alt) THEN
        RAISE EXCEPTION 'Para alterar uma questão, crie uma nova versão.' USING ERRCODE = 'P0001';
    END IF;
    IF OLD.archived AND NOT NEW.archived THEN
        RAISE EXCEPTION 'Questão arquivada não volta a ficar ativa.' USING ERRCODE = 'P0001';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_questions_versioned BEFORE UPDATE OR DELETE ON questions FOR EACH ROW EXECUTE FUNCTION protect_question_content();
CREATE TRIGGER tr_options_immutable BEFORE UPDATE OR DELETE ON question_options FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_questions_audit AFTER INSERT OR UPDATE ON questions FOR EACH ROW EXECUTE FUNCTION audit_change();

-- Questões sorteadas em cada sessão, na ordem apresentada ao aluno.
CREATE TABLE assessment_session_questions (
    session_id uuid NOT NULL REFERENCES assessment_sessions(id),
    question_id uuid NOT NULL REFERENCES questions(id),
    position integer NOT NULL CHECK (position > 0),
    PRIMARY KEY (session_id, question_id),
    UNIQUE (session_id, position)
);
CREATE TRIGGER tr_session_questions_immutable BEFORE UPDATE OR DELETE ON assessment_session_questions
FOR EACH ROW EXECUTE FUNCTION protect_history();
-- Sessões abertas antes desta versão passam a usar todas as questões existentes até serem encerradas.
INSERT INTO assessment_session_questions(session_id, question_id, position)
SELECT s.id, q.id, row_number() OVER (PARTITION BY s.id ORDER BY q.position)
FROM assessment_sessions s JOIN questions q ON q.assessment_id = s.assessment_id
WHERE s.closed_at IS NULL;

-- Rascunho só para questões sorteadas na sessão.
CREATE FUNCTION require_drawn_question() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM assessment_session_questions WHERE session_id = NEW.session_id AND question_id = NEW.question_id) THEN
        RAISE EXCEPTION 'Questão não sorteada para esta sessão.' USING ERRCODE = 'P0001';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_drafts_drawn BEFORE INSERT OR UPDATE ON assessment_drafts FOR EACH ROW EXECUTE FUNCTION require_drawn_question();

-- Cria ou edita (nova versão) uma questão. A validação de alternativas acontece no fechamento da transação.
CREATE PROCEDURE sp_save_question(p_assessment uuid, p_replaces uuid, p_prompt text, p_explanation text, p_options jsonb, INOUT p_question uuid)
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE v_assessment uuid := p_assessment; v_position integer; v_version integer := 0; v_image text; v_alt text;
BEGIN
    IF p_replaces IS NOT NULL THEN
        SELECT assessment_id INTO v_assessment FROM questions WHERE id = p_replaces;
    END IF;
    PERFORM 1 FROM assessments WHERE id = v_assessment FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Avaliação não encontrada.' USING ERRCODE = 'P0001'; END IF;
    IF jsonb_typeof(p_options) <> 'array' OR jsonb_array_length(p_options) NOT BETWEEN 2 AND 6 THEN
        RAISE EXCEPTION 'Cada questão deve ter de 2 a 6 alternativas e uma correta.' USING ERRCODE = 'P0001';
    END IF;
    IF p_replaces IS NOT NULL THEN
        SELECT position, version, image_path, image_alt INTO v_position, v_version, v_image, v_alt
        FROM questions WHERE id = p_replaces AND NOT archived FOR UPDATE;
        IF NOT FOUND THEN RAISE EXCEPTION 'Questão já substituída ou arquivada. Atualize a lista.' USING ERRCODE = 'P0001'; END IF;
        UPDATE questions SET archived = true WHERE id = p_replaces;
    ELSE
        SELECT coalesce(max(position), 0) + 1 INTO v_position FROM questions WHERE assessment_id = v_assessment;
    END IF;
    INSERT INTO questions(assessment_id, prompt, position, version, previous_version_id, explanation, image_path, image_alt)
    VALUES (v_assessment, p_prompt, v_position, v_version + 1, p_replaces, nullif(p_explanation, ''), v_image, v_alt)
    RETURNING id INTO p_question;
    INSERT INTO question_options(question_id, text, is_correct, position)
    SELECT p_question, x.value->>'text', (x.value->>'correct')::boolean, x.ordinality
    FROM jsonb_array_elements(p_options) WITH ORDINALITY x;
END $$;

-- Arquiva sem apagar. Não deixa o banco menor que a quantidade sorteada.
CREATE PROCEDURE sp_archive_question(p_question uuid)
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE v_assessment uuid; v_draw integer; v_active integer;
BEGIN
    SELECT assessment_id INTO v_assessment FROM questions WHERE id = p_question AND NOT archived;
    IF NOT FOUND THEN RAISE EXCEPTION 'Questão não encontrada ou já arquivada.' USING ERRCODE = 'P0001'; END IF;
    SELECT draw_count INTO v_draw FROM assessments WHERE id = v_assessment FOR UPDATE;
    SELECT count(*) INTO v_active FROM questions WHERE assessment_id = v_assessment AND NOT archived;
    IF v_draw IS NOT NULL AND v_active - 1 < v_draw THEN
        RAISE EXCEPTION 'O banco ficaria menor que a quantidade sorteada (%). Diminua o sorteio antes de arquivar.', v_draw USING ERRCODE = 'P0001';
    END IF;
    UPDATE questions SET archived = true WHERE id = p_question;
END $$;

-- Configuração da avaliação; o sorteio não pode ser maior que o banco de questões ativas.
CREATE PROCEDURE sp_configure_assessment(p_assessment uuid, p_title text, p_time_limit integer, p_draw integer, p_shuffle boolean)
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE v_active integer;
BEGIN
    PERFORM 1 FROM assessments WHERE id = p_assessment FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Avaliação não encontrada.' USING ERRCODE = 'P0001'; END IF;
    SELECT count(*) INTO v_active FROM questions WHERE assessment_id = p_assessment AND NOT archived;
    IF p_draw IS NOT NULL AND p_draw > v_active THEN
        RAISE EXCEPTION 'O sorteio (%) é maior que o banco de questões ativas (%).', p_draw, v_active USING ERRCODE = 'P0001';
    END IF;
    UPDATE assessments SET title = p_title, time_limit_minutes = p_time_limit, draw_count = p_draw, shuffle_options = p_shuffle
    WHERE id = p_assessment;
END $$;

-- Sorteio feito no servidor, na mesma transação que cria a sessão. A ordem segue a posição definida pela equipe.
CREATE OR REPLACE FUNCTION fn_start_assessment(p_user uuid, p_assessment uuid) RETURNS assessment_sessions LANGUAGE plpgsql
SET search_path = saai, pg_temp AS $$
DECLARE result assessment_sessions%ROWTYPE; duration integer; draw integer; available integer;
BEGIN
    PERFORM 1 FROM users WHERE id = p_user AND active AND role = 'Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Apenas alunos ativos podem iniciar avaliação.' USING ERRCODE = 'P0001'; END IF;
    SELECT a.time_limit_minutes, a.draw_count INTO duration, draw FROM assessments a JOIN courses c ON c.id = a.course_id AND c.published
        JOIN enrollments e ON e.course_id = c.id AND e.user_id = p_user WHERE a.id = p_assessment
        AND (a.prerequisite_lesson_id IS NULL OR EXISTS(SELECT 1 FROM lessons l WHERE l.id = a.prerequisite_lesson_id AND l.archived)
            OR EXISTS(SELECT 1 FROM lesson_progress p WHERE p.user_id = p_user AND p.lesson_id = a.prerequisite_lesson_id AND p.learning_cycle = e.learning_cycle));
    IF NOT FOUND THEN RAISE EXCEPTION 'Avaliação indisponível ou matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    SELECT * INTO result FROM assessment_sessions WHERE user_id = p_user AND assessment_id = p_assessment AND closed_at IS NULL;
    IF FOUND THEN RETURN result; END IF;
    SELECT count(*) INTO available FROM questions WHERE assessment_id = p_assessment AND NOT archived;
    IF available = 0 THEN RAISE EXCEPTION 'Esta avaliação ainda não tem questões ativas.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO assessment_sessions(user_id, assessment_id, deadline)
    VALUES (p_user, p_assessment, clock_timestamp() + make_interval(mins => duration)) RETURNING * INTO result;
    INSERT INTO assessment_session_questions(session_id, question_id, position)
    SELECT result.id, picked.id, row_number() OVER (ORDER BY picked.position)
    FROM (SELECT id, position FROM questions WHERE assessment_id = p_assessment AND NOT archived
          ORDER BY random() LIMIT least(coalesce(draw, available), available)) picked;
    RETURN result;
END $$;

-- Correção conta só as questões sorteadas na sessão; questões em branco valem zero.
CREATE OR REPLACE PROCEDURE sp_submit_timed_assessment(p_user uuid, p_assessment uuid, p_operation uuid, p_answers jsonb, p_session uuid, INOUT p_attempt uuid)
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE session assessment_sessions%ROWTYPE; effective jsonb; canonical jsonb; fingerprint text; previous attempts%ROWTYPE; total integer; valid integer; correct integer;
BEGIN
    PERFORM 1 FROM users WHERE id = p_user AND active AND role = 'Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aluno indisponível.' USING ERRCODE = 'P0001'; END IF;
    SELECT * INTO previous FROM attempts WHERE user_id = p_user AND operation_id = p_operation;
    IF FOUND THEN
        SELECT jsonb_agg(x ORDER BY x->>'questionId') INTO canonical FROM jsonb_array_elements(p_answers) x;
        fingerprint := encode(sha256(convert_to(coalesce(canonical, '[]'::jsonb)::text, 'UTF8')), 'hex');
        IF previous.assessment_id <> p_assessment OR (previous.request_hash <> fingerprint AND NOT EXISTS(
            SELECT 1 FROM assessment_sessions WHERE id = p_session AND user_id = p_user AND attempt_id = previous.id AND submitted_request_hash = fingerprint)) THEN
            RAISE EXCEPTION 'Operação reutilizada com respostas diferentes.' USING ERRCODE = 'P0001'; END IF;
        IF p_session IS NOT NULL AND NOT EXISTS(SELECT 1 FROM assessment_sessions WHERE id = p_session AND user_id = p_user AND assessment_id = p_assessment AND attempt_id = previous.id) THEN
            RAISE EXCEPTION 'Sessão não corresponde à tentativa.' USING ERRCODE = 'P0001'; END IF;
        p_attempt := previous.id; RETURN;
    END IF;
    IF NOT EXISTS(SELECT 1 FROM assessments a JOIN courses c ON c.id = a.course_id AND c.published
        JOIN enrollments e ON e.course_id = c.id AND e.user_id = p_user WHERE a.id = p_assessment) THEN
        RAISE EXCEPTION 'Avaliação indisponível ou matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    IF p_session IS NULL THEN session := fn_start_assessment(p_user, p_assessment);
    ELSE SELECT * INTO session FROM assessment_sessions WHERE id = p_session AND user_id = p_user AND assessment_id = p_assessment FOR UPDATE;
        IF NOT FOUND THEN RAISE EXCEPTION 'Sessão de avaliação inválida.' USING ERRCODE = 'P0001'; END IF;
    END IF;
    IF session.closed_at IS NOT NULL THEN RAISE EXCEPTION 'Esta sessão já foi enviada.' USING ERRCODE = 'P0001'; END IF;
    IF clock_timestamp() > session.deadline THEN
        SELECT coalesce(jsonb_agg(jsonb_build_object('questionId', question_id, 'optionId', option_id)), '[]'::jsonb) INTO effective
        FROM assessment_drafts WHERE session_id = session.id;
    ELSE effective := p_answers; END IF;
    IF jsonb_typeof(effective) <> 'array' OR jsonb_array_length(effective) > 50 THEN RAISE EXCEPTION 'Respostas inválidas.' USING ERRCODE = 'P0001'; END IF;
    SELECT count(*) INTO total FROM assessment_session_questions WHERE session_id = session.id;
    IF total = 0 OR jsonb_array_length(effective) > total OR jsonb_array_length(effective) <> (SELECT count(DISTINCT x->>'questionId') FROM jsonb_array_elements(effective) x) THEN
        RAISE EXCEPTION 'Questões duplicadas ou quantidade inválida.' USING ERRCODE = 'P0001'; END IF;
    SELECT count(*), count(*) FILTER (WHERE o.is_correct) INTO valid, correct
    FROM jsonb_array_elements(effective) x
    JOIN assessment_session_questions sq ON sq.session_id = session.id AND sq.question_id = (x->>'questionId')::uuid
    JOIN question_options o ON o.id = (x->>'optionId')::uuid AND o.question_id = sq.question_id;
    IF valid <> jsonb_array_length(effective) THEN
        RAISE EXCEPTION 'Questão não sorteada para esta sessão ou alternativa de outra questão.' USING ERRCODE = 'P0001'; END IF;
    SELECT coalesce(jsonb_agg(x ORDER BY x->>'questionId'), '[]'::jsonb) INTO canonical FROM jsonb_array_elements(effective) x;
    fingerprint := encode(sha256(convert_to(canonical::text, 'UTF8')), 'hex');
    INSERT INTO attempts(user_id, assessment_id, operation_id, request_hash, score)
        VALUES (p_user, p_assessment, p_operation, fingerprint, round(100.0 * correct / total, 2)) RETURNING id INTO p_attempt;
    INSERT INTO answers(attempt_id, question_id, option_id)
        SELECT p_attempt, (x->>'questionId')::uuid, (x->>'optionId')::uuid FROM jsonb_array_elements(effective) x;
    SELECT coalesce(jsonb_agg(x ORDER BY x->>'questionId'), '[]'::jsonb) INTO canonical FROM jsonb_array_elements(p_answers) x;
    UPDATE assessment_sessions SET closed_at = clock_timestamp(), attempt_id = p_attempt,
        submitted_request_hash = encode(sha256(convert_to(canonical::text, 'UTF8')), 'hex') WHERE id = session.id;
END $$;

-- Correção comentada, disponível só depois do envio e só para as questões sorteadas daquela tentativa.
CREATE FUNCTION fn_attempt_review(p_user uuid, p_attempt uuid)
RETURNS TABLE(question_id uuid, selected_option_id uuid, correct_option_id uuid, explanation varchar)
LANGUAGE sql STABLE SET search_path = saai, pg_temp AS $$
SELECT sq.question_id, an.option_id, o.id, q.explanation
FROM attempts t
JOIN assessment_sessions s ON s.attempt_id = t.id
JOIN assessment_session_questions sq ON sq.session_id = s.id
JOIN questions q ON q.id = sq.question_id
JOIN question_options o ON o.question_id = q.id AND o.is_correct
LEFT JOIN answers an ON an.attempt_id = t.id AND an.question_id = sq.question_id
WHERE t.id = p_attempt AND t.user_id = p_user
ORDER BY sq.position;
$$;

-- ===================== E-mail =====================

-- Contas existentes ficam confirmadas; novos cadastros só entram depois de confirmar o e-mail.
ALTER TABLE users ADD COLUMN email_confirmed_at timestamptz DEFAULT now();
ALTER TABLE users ALTER COLUMN email_confirmed_at DROP DEFAULT;

-- Tokens de uso único. Só o hash SHA-256 é guardado; tokens não entram na auditoria.
CREATE TABLE email_tokens (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id),
    purpose varchar(8) NOT NULL CHECK (purpose IN ('confirm', 'reset')),
    token_hash char(64) NOT NULL UNIQUE,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    used_at timestamptz,
    CHECK (expires_at > created_at)
);
CREATE INDEX ix_email_tokens_open ON email_tokens(user_id, purpose) WHERE used_at IS NULL;

-- Fila de saída (outbox): só o usuário e o modelo. O endereço é lido no envio e o token é gerado nessa hora.
CREATE TABLE email_outbox (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id),
    template varchar(16) NOT NULL CHECK (template IN ('confirm_email', 'password_reset')),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    attempts integer NOT NULL DEFAULT 0 CHECK (attempts >= 0),
    next_attempt_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    sent_at timestamptz,
    failed_at timestamptz,
    last_error varchar(200)
);
CREATE INDEX ix_email_outbox_pending ON email_outbox(next_attempt_at) WHERE sent_at IS NULL AND failed_at IS NULL;
CREATE INDEX ix_email_outbox_user ON email_outbox(user_id, template, created_at DESC);

-- Cadastro sem confirmação gera o e-mail na mesma transação.
CREATE FUNCTION enqueue_confirmation_email() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    INSERT INTO email_outbox(user_id, template) VALUES (NEW.id, 'confirm_email');
    RETURN NEW;
END $$;
CREATE TRIGGER tr_users_confirmation_email AFTER INSERT ON users FOR EACH ROW
WHEN (NEW.email_confirmed_at IS NULL) EXECUTE FUNCTION enqueue_confirmation_email();

GRANT SELECT, INSERT, UPDATE ON email_tokens, email_outbox TO educatech_app;
GRANT SELECT, INSERT ON assessment_session_questions TO educatech_app;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA saai FROM PUBLIC;
REVOKE EXECUTE ON ALL PROCEDURES IN SCHEMA saai FROM PUBLIC;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA saai TO educatech_app;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA saai TO educatech_app;
-- A correção antiga (sem sessão e sem sorteio) deixa de ser acessível à aplicação.
REVOKE EXECUTE ON PROCEDURE sp_submit_assessment(uuid, uuid, uuid, jsonb, uuid) FROM educatech_app;
INSERT INTO schema_versions(version) VALUES (9);
COMMIT;
