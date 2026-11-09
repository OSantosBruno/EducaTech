-- Limite de tentativas por avaliação e troca de perfil restrita a uma procedure.
-- Nenhuma tentativa, nota ou usuário existente é alterado; avaliações existentes passam a ter o limite padrão (3).
BEGIN;
SET LOCAL search_path = saai, public;

-- ===================== Limite de tentativas =====================
-- Sem limite, envios repetidos revelavam o gabarito pela correção comentada. Vale a maior nota entre as tentativas.
ALTER TABLE assessments ADD COLUMN max_attempts integer NOT NULL DEFAULT 3 CHECK (max_attempts BETWEEN 1 AND 20);

DROP PROCEDURE sp_configure_assessment(uuid, text, integer, integer, boolean);
CREATE PROCEDURE sp_configure_assessment(p_assessment uuid, p_title text, p_time_limit integer, p_draw integer, p_shuffle boolean, p_max_attempts integer)
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE v_active integer;
BEGIN
    PERFORM 1 FROM assessments WHERE id = p_assessment FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Avaliação não encontrada.' USING ERRCODE = 'P0001'; END IF;
    SELECT count(*) INTO v_active FROM questions WHERE assessment_id = p_assessment AND NOT archived;
    IF p_draw IS NOT NULL AND p_draw > v_active THEN
        RAISE EXCEPTION 'O sorteio (%) é maior que o banco de questões ativas (%).', p_draw, v_active USING ERRCODE = 'P0001';
    END IF;
    UPDATE assessments SET title = p_title, time_limit_minutes = p_time_limit, draw_count = p_draw, shuffle_options = p_shuffle,
        max_attempts = p_max_attempts
    WHERE id = p_assessment;
END $$;

-- Igual à versão 009, com a verificação do limite antes de abrir uma sessão nova.
-- Uma sessão já aberta é sempre devolvida: ela corresponde a uma tentativa já contada.
CREATE OR REPLACE FUNCTION fn_start_assessment(p_user uuid, p_assessment uuid) RETURNS assessment_sessions LANGUAGE plpgsql
SET search_path = saai, pg_temp AS $$
DECLARE result assessment_sessions%ROWTYPE; duration integer; draw integer; available integer; allowed integer; used integer;
BEGIN
    PERFORM 1 FROM users WHERE id = p_user AND active AND role = 'Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Apenas alunos ativos podem iniciar avaliação.' USING ERRCODE = 'P0001'; END IF;
    SELECT a.time_limit_minutes, a.draw_count, a.max_attempts INTO duration, draw, allowed FROM assessments a JOIN courses c ON c.id = a.course_id AND c.published
        JOIN enrollments e ON e.course_id = c.id AND e.user_id = p_user WHERE a.id = p_assessment
        AND (a.prerequisite_lesson_id IS NULL OR EXISTS(SELECT 1 FROM lessons l WHERE l.id = a.prerequisite_lesson_id AND l.archived)
            OR EXISTS(SELECT 1 FROM lesson_progress p WHERE p.user_id = p_user AND p.lesson_id = a.prerequisite_lesson_id AND p.learning_cycle = e.learning_cycle));
    IF NOT FOUND THEN RAISE EXCEPTION 'Avaliação indisponível ou matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    SELECT * INTO result FROM assessment_sessions WHERE user_id = p_user AND assessment_id = p_assessment AND closed_at IS NULL;
    IF FOUND THEN RETURN result; END IF;
    SELECT count(*) INTO used FROM attempts WHERE user_id = p_user AND assessment_id = p_assessment;
    IF used >= allowed THEN
        RAISE EXCEPTION 'Você já usou as % tentativas desta avaliação. Vale a maior nota obtida.', allowed USING ERRCODE = 'P0001';
    END IF;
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

-- Igual à versão 009, recusando envio sem nenhuma resposta dentro do prazo
-- (depois do prazo, o envio usa os rascunhos salvos, mesmo vazios, e a nota é zero).
CREATE OR REPLACE PROCEDURE sp_submit_timed_assessment(p_user uuid, p_assessment uuid, p_operation uuid, p_answers jsonb, p_session uuid, INOUT p_attempt uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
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
    IF clock_timestamp() <= session.deadline AND jsonb_array_length(effective) = 0 THEN
        RAISE EXCEPTION 'Responda ao menos uma questão antes de enviar.' USING ERRCODE = 'P0001'; END IF;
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

-- ===================== Troca de perfil =====================
-- A aplicação deixa de alterar perfil, situação e aprovação diretamente: só por esta procedure,
-- que revalida o administrador sob lock e encerra as sessões da conta alterada.
-- Códigos próprios: ET403 vira 403 e ET404 vira 404 na API (Database.Translate).
CREATE PROCEDURE sp_set_user_access(p_actor uuid, p_target uuid, p_role varchar, p_active boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF p_actor = p_target THEN
        RAISE EXCEPTION 'Altere outra conta para evitar remover seu próprio acesso.' USING ERRCODE = 'P0001'; END IF;
    -- Lock compartilhado entre administradores: dois admins rebaixando um ao outro ao mesmo tempo são serializados,
    -- e o segundo já não é admin quando chega a vez dele.
    PERFORM pg_advisory_xact_lock(918232);
    IF NOT EXISTS(SELECT 1 FROM users WHERE id = p_actor AND active AND role = 'Admin') THEN
        RAISE EXCEPTION 'Seu perfil não permite alterar acessos.' USING ERRCODE = 'ET403'; END IF;
    -- Ativar uma conta pendente equivale a aprová-la.
    UPDATE users SET role = p_role, active = p_active, pending_approval = pending_approval AND NOT p_active,
        token_version = token_version + 1
    WHERE id = p_target;
    IF NOT FOUND THEN RAISE EXCEPTION 'Usuário não encontrado.' USING ERRCODE = 'ET404'; END IF;
    UPDATE refresh_tokens SET revoked_at = now() WHERE user_id = p_target AND revoked_at IS NULL;
END $$;

-- Cadastro feito pela aplicação só cria aluno ou professor (o perfil vem do domínio do e-mail).
-- Administradores e coordenadores nascem do provisionamento (proprietário) ou da procedure acima.
-- Vale para a conta da aplicação e para qualquer login membro dela; o proprietário não é afetado.
CREATE FUNCTION guard_user_insert_role() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.role NOT IN ('Student', 'Teacher') AND pg_has_role(current_user, 'educatech_app', 'MEMBER')
        AND NOT (SELECT rolsuper FROM pg_roles WHERE rolname = current_user) THEN
        RAISE EXCEPTION 'Perfil inválido para cadastro.' USING ERRCODE = 'P0001'; END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_users_insert_role BEFORE INSERT ON users FOR EACH ROW EXECUTE FUNCTION guard_user_insert_role();

REVOKE UPDATE ON users FROM educatech_app;
GRANT UPDATE (name, password_hash, token_version, email_confirmed_at) ON users TO educatech_app;

REVOKE EXECUTE ON PROCEDURE sp_configure_assessment(uuid, text, integer, integer, boolean, integer), sp_set_user_access(uuid, uuid, varchar, boolean) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION guard_user_insert_role() FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE sp_configure_assessment(uuid, text, integer, integer, boolean, integer), sp_set_user_access(uuid, uuid, varchar, boolean) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (11);
COMMIT;
