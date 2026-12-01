using System.Text.Json;
using EducaTech.Application;
using EducaTech.Domain;
using Npgsql;

namespace EducaTech.Infrastructure;

public sealed class LearningRepository(Database db, IRichTextRenderer richText) : ILearningRepository
{
    public Task<IReadOnlyList<CourseDto>> Courses(bool includeDrafts, int page, CancellationToken ct, Guid? actor = null) => db.Read<IReadOnlyList<CourseDto>>(async c =>
    {
        await using var cmd = Database.Command(c, """
            SELECT c.id,c.title,c.description,c.published,
            (SELECT count(*)::integer FROM saai.lessons l JOIN saai.modules m ON m.id=l.module_id WHERE m.course_id=c.id AND NOT l.archived),
            c.sequential,c.workload_hours,saai.fn_can_manage_course($3,c.id),c.color,c.icon
            FROM saai.courses c WHERE c.published OR ($1 AND saai.fn_can_manage_course($3,c.id)) ORDER BY c.title,c.id LIMIT 50 OFFSET $2
            """, includeDrafts, (page - 1) * 50, actor ?? Guid.Empty);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<CourseDto> result = [];
        while (await r.ReadAsync(ct)) result.Add(new(r.GetGuid(0), r.GetString(1), r.GetString(2), r.GetBoolean(3), r.GetInt32(4), r.GetBoolean(5), r.GetInt32(6), r.GetBoolean(7),
            r.GetString(8), r.GetString(9)));
        return result;
    }, ct);

    public Task<Guid> SaveCourse(Guid actor, Guid? id, Course course, CancellationToken ct) => db.Write(actor, async c =>
    {
        if (id.HasValue) await DemandManage(c, actor, id.Value, ct);
        // Edição: cor e ícone não informados (null) mantêm os atuais.
        await using var cmd = id.HasValue
            ? Database.Command(c, """
                UPDATE saai.courses SET title=$2,description=$3,published=$4,sequential=$5,workload_hours=$6,
                    color=coalesce($7::varchar,color),icon=coalesce($8::varchar,icon)
                WHERE id=$1 RETURNING id
                """,
                id.Value, course.Title, course.Description, course.Published, course.Sequential, course.WorkloadHours,
                (object?)course.Color ?? DBNull.Value, (object?)course.Icon ?? DBNull.Value)
            : Database.Command(c, "INSERT INTO saai.courses(title,description,published,sequential,workload_hours,color,icon) VALUES($1,$2,$3,$4,$5,$6,$7) RETURNING id",
                course.Title, course.Description, course.Published, course.Sequential, course.WorkloadHours,
                course.Color ?? CourseAppearance.DefaultColor, course.Icon ?? CourseAppearance.DefaultIcon);
        var result = (Guid)(await cmd.ExecuteScalarAsync(ct) ?? throw new BusinessException("Curso não encontrado.", 404));
        if (!id.HasValue)
        {
            await using var assign = Database.Command(c, "INSERT INTO saai.course_teachers(course_id,user_id) SELECT $1,$2 WHERE EXISTS(SELECT 1 FROM saai.users WHERE id=$2 AND role='Teacher')", result, actor);
            await assign.ExecuteNonQueryAsync(ct);
        }
        return result;
    }, ct);

    public Task<Guid> SaveLesson(Guid actor, Guid course, LessonInput input, CancellationToken ct) => db.Write(actor, async c =>
    {
        await DemandManage(c, actor, course, ct);
        Guid moduleId;
        // A nova posição do módulo é calculada sob lock do curso.
        await using (var guard = Database.Command(c, "SELECT id FROM saai.courses WHERE id=$1 FOR UPDATE", course))
            if (await guard.ExecuteScalarAsync(ct) is null) throw new BusinessException("Curso não encontrado.", 404);
        if (input.ModuleId.HasValue)
        {
            await using var existing = Database.Command(c, "SELECT id FROM saai.modules WHERE id=$1 AND course_id=$2", input.ModuleId.Value, course);
            moduleId = (Guid)(await existing.ExecuteScalarAsync(ct) ?? throw new BusinessException("Módulo não pertence ao curso."));
        }
        else
        {
            await using var create = Database.Command(c, """
                INSERT INTO saai.modules(course_id,title,position,available_from)
                SELECT $1,$2,coalesce(max(position),0)+1,NULLIF($3,'')::timestamptz FROM saai.modules WHERE course_id=$1 RETURNING id
                """, course, input.ModuleTitle.Trim(), input.AvailableFrom?.ToString("O") ?? "");
            moduleId = (Guid)(await create.ExecuteScalarAsync(ct))!;
        }
        await using var cmd = Database.Command(c,
            "INSERT INTO saai.lessons(module_id,title,content,position,content_format) VALUES($1,$2,$3,$4,$5) RETURNING id",
            moduleId, input.Title.Trim(), ContentText.Normalize(input.Content, input.ContentFormat, 40000, "Conteúdo"), input.Position, input.ContentFormat);
        return (Guid)(await cmd.ExecuteScalarAsync(ct))!;
    }, ct);

    public Task<IReadOnlyList<LessonDto>> Lessons(Guid user, Guid course, bool staff, CancellationToken ct) => db.Read<IReadOnlyList<LessonDto>>(async c =>
    {
        await DemandCourseAccess(c, user, course, staff, ct);
        await using var cmd = Database.Command(c, """
            SELECT l.id,m.id,m.title,l.title,
            CASE WHEN $3 OR saai.fn_lesson_available($1,l.id) THEN l.content ELSE '' END,
            l.position,p.lesson_id IS NOT NULL,($3 OR saai.fn_lesson_available($1,l.id)),coalesce(e.learning_cycle,1),m.position,m.available_from,l.content_format
            FROM saai.modules m JOIN saai.lessons l ON l.module_id=m.id
            LEFT JOIN saai.enrollments e ON e.course_id=m.course_id AND e.user_id=$1
            LEFT JOIN saai.lesson_progress p ON p.lesson_id=l.id AND p.user_id=$1 AND p.learning_cycle=e.learning_cycle
            WHERE m.course_id=$2 AND NOT l.archived ORDER BY m.position,l.position
            """, user, course, staff);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<LessonDto> result = [];
        while (await r.ReadAsync(ct))
        {
            var content = r.GetString(4);
            var available = r.GetBoolean(7);
            var format = r.GetString(11);
            var html = available && format == "markdown" ? richText.RenderMarkdown(content) : null;
            result.Add(new(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetString(3), content, format, html,
                r.GetInt32(5), r.GetBoolean(6), available, r.GetInt32(8), r.GetInt32(9),
                r.IsDBNull(10) ? null : r.GetFieldValue<DateTimeOffset>(10)));
        }
        return result;
    }, ct);

    public Task<LessonDetailDto?> Lesson(Guid user, Guid lesson, bool staff, CancellationToken ct) => db.Read<LessonDetailDto?>(async c =>
    {
        Guid course;
        await using (var target = Database.Command(c,
            "SELECT m.course_id FROM saai.lessons l JOIN saai.modules m ON m.id=l.module_id WHERE l.id=$1 AND NOT l.archived", lesson))
        {
            if (await target.ExecuteScalarAsync(ct) is not Guid found) return null;
            course = found;
        }
        await DemandCourseAccess(c, user, course, staff, ct);
        // Anterior e próxima seguem a mesma ordem da lista da disciplina, ignorando atividades arquivadas.
        await using var cmd = Database.Command(c, """
            WITH ordered AS (
                SELECT l.id,lag(l.id) OVER w AS previous_id,lead(l.id) OVER w AS next_id
                FROM saai.lessons l JOIN saai.modules m ON m.id=l.module_id
                WHERE m.course_id=$4 AND NOT l.archived WINDOW w AS (ORDER BY m.position,l.position)
            )
            SELECT l.id,c.id,c.title,c.sequential,m.id,m.title,m.position,l.title,
            CASE WHEN $3 OR saai.fn_lesson_available($1,l.id) THEN l.content ELSE '' END,
            l.position,p.lesson_id IS NOT NULL,($3 OR saai.fn_lesson_available($1,l.id)),m.available_from,
            coalesce(e.learning_cycle,1),o.previous_id,o.next_id,
            CASE WHEN p.lesson_id IS NULL THEN 'not_completed' ELSE saai.fn_undo_blocker($1,l.id) END,l.content_format
            FROM ordered o JOIN saai.lessons l ON l.id=o.id JOIN saai.modules m ON m.id=l.module_id
            JOIN saai.courses c ON c.id=m.course_id
            LEFT JOIN saai.enrollments e ON e.course_id=c.id AND e.user_id=$1
            LEFT JOIN saai.lesson_progress p ON p.lesson_id=l.id AND p.user_id=$1 AND p.learning_cycle=e.learning_cycle
            WHERE l.id=$2
            """, user, lesson, staff, course);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        if (!await r.ReadAsync(ct)) return null;
        var blocker = r.IsDBNull(16) ? null : r.GetString(16);
        var content = r.GetString(8);
        var available = r.GetBoolean(11);
        var format = r.GetString(17);
        var html = available && format == "markdown" ? richText.RenderMarkdown(content) : null;
        return new LessonDetailDto(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetBoolean(3), r.GetGuid(4), r.GetString(5), r.GetInt32(6),
            r.GetString(7), content, format, html, r.GetInt32(9), r.GetBoolean(10), available,
            r.IsDBNull(12) ? null : r.GetFieldValue<DateTimeOffset>(12), r.GetInt32(13),
            r.IsDBNull(14) ? null : r.GetGuid(14), r.IsDBNull(15) ? null : r.GetGuid(15),
            !staff && blocker is null, UndoMessage(blocker));
    }, ct);

    private static string? UndoMessage(string? blocker) => blocker switch
    {
        "certificate" => "O certificado desta disciplina já foi emitido; a conclusão não pode ser desfeita.",
        "later_lesson" => "Para desfazer, desmarque antes as atividades concluídas depois desta.",
        _ => null
    };

    public Task Enroll(Guid user, Guid course, CancellationToken ct) => db.Write(user, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_enroll($1,$2)", user, course);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task CancelEnrollment(Guid actor, Guid user, Guid course, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_cancel_enrollment($1,$2,$3)", actor, user, course);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task<IReadOnlyList<EnrollmentDto>> Enrollments(Guid user, bool includeCancelled, CancellationToken ct) => db.Read<IReadOnlyList<EnrollmentDto>>(async c =>
    {
        await using var cmd = Database.Command(c, "SELECT id,course_id,course_title,total_lessons,completed_lessons,progress,learning_cycle,cancelled_at FROM saai.v_enrollment_progress WHERE user_id=$1 AND ($2 OR cancelled_at IS NULL) ORDER BY course_title", user, includeCancelled);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<EnrollmentDto> result = [];
        while (await r.ReadAsync(ct)) result.Add(new(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetInt32(3), r.GetInt32(4), r.GetDecimal(5), r.GetInt32(6), r.IsDBNull(7) ? null : r.GetFieldValue<DateTimeOffset>(7)));
        return result;
    }, ct);

    public Task Complete(Guid user, ProgressOperation operation, CancellationToken ct) => db.Write(user, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_complete_lesson($1,$2,$3,$4)", user, operation.LessonId, operation.OperationId, operation.LearningCycle);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    // Desfazer vindo da fila offline: usa o identificador e o ciclo da operação, como a conclusão.
    public Task Undo(Guid user, ProgressOperation operation, CancellationToken ct) => db.Write(user, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_undo_lesson_completion($1,$2,$3,$4)", user, operation.LessonId, operation.OperationId, operation.LearningCycle);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task UndoCompletion(Guid user, Guid lesson, CancellationToken ct) => db.Write(user, async c =>
    {
        // O desfazer pela Web vale sempre para o ciclo atual; a operação recebe um identificador próprio.
        await using var cycle = Database.Command(c, """
            SELECT e.learning_cycle FROM saai.enrollments e JOIN saai.modules m ON m.course_id=e.course_id
            JOIN saai.lessons l ON l.module_id=m.id WHERE e.user_id=$1 AND l.id=$2 AND e.cancelled_at IS NULL
            """, user, lesson);
        if (await cycle.ExecuteScalarAsync(ct) is not int current)
            throw new BusinessException("Atividade indisponível ou matrícula inexistente.", 404);
        await using var cmd = Database.Command(c, "CALL saai.sp_undo_lesson_completion($1,$2,$3,$4)", user, lesson, Guid.NewGuid(), current);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    private static async Task DemandCourseAccess(NpgsqlConnection c, Guid user, Guid course, bool staff, CancellationToken ct)
    {
        await using var cmd = Database.Command(c, """
            SELECT EXISTS(SELECT 1 FROM saai.courses c WHERE c.id=$2 AND
            (($3 AND saai.fn_can_manage_course($1,c.id)) OR (c.published AND saai.fn_active_enrollment($1,c.id))))
            """, user, course, staff);
        if (!(bool)(await cmd.ExecuteScalarAsync(ct))!) throw new BusinessException("Curso indisponível ou matrícula inexistente.", 403);
    }

    internal static async Task DemandManage(NpgsqlConnection c, Guid actor, Guid course, CancellationToken ct)
    {
        await using var cmd = Database.Command(c, "SELECT saai.fn_can_manage_course($1,$2)", actor, course);
        if (!(bool)(await cmd.ExecuteScalarAsync(ct))!) throw new BusinessException("Disciplina não atribuída a este professor.", 403);
    }

    public Task<IReadOnlyList<AssessmentSummary>> Assessments(Guid user, Guid course, bool staff, CancellationToken ct) => db.Read<IReadOnlyList<AssessmentSummary>>(async c =>
    {
        await DemandCourseAccess(c, user, course, staff, ct);
        await using var cmd = Database.Command(c, """
            SELECT a.id,a.title,coalesce(a.draw_count,count(q.id))::integer,
                ($3 OR a.prerequisite_lesson_id IS NULL OR EXISTS(SELECT 1 FROM saai.lessons l WHERE l.id=a.prerequisite_lesson_id AND l.archived)
                OR EXISTS(SELECT 1 FROM saai.lesson_progress p JOIN saai.enrollments e ON e.user_id=p.user_id AND e.course_id=a.course_id
                    WHERE p.user_id=$2 AND p.lesson_id=a.prerequisite_lesson_id AND p.learning_cycle=e.learning_cycle))
            FROM saai.assessments a LEFT JOIN saai.questions q ON q.assessment_id=a.id AND NOT q.archived WHERE a.course_id=$1 GROUP BY a.id ORDER BY a.created_at
            """, course, user, staff);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<AssessmentSummary> result = [];
        while (await r.ReadAsync(ct)) result.Add(new(r.GetGuid(0), r.GetString(1), r.GetInt32(2), r.GetBoolean(3)));
        return result;
    }, ct);

    public Task<AssessmentDto?> Assessment(Guid user, Guid id, bool staff, CancellationToken ct) => db.Read<AssessmentDto?>(async c =>
    {
        Guid course; string title; int duration; int? draw; bool shuffle; int maxAttempts; int used;
        await using (var find = Database.Command(c, """
            SELECT course_id,title,time_limit_minutes,draw_count,shuffle_options,max_attempts,
                (SELECT count(*)::integer FROM saai.attempts t WHERE t.assessment_id=a.id AND t.user_id=$2)
            FROM saai.assessments a WHERE id=$1
            """, id, user))
        {
            await using var r = await find.ExecuteReaderAsync(ct);
            if (!await r.ReadAsync(ct)) return null;
            course = r.GetGuid(0); title = r.GetString(1); duration = r.GetInt32(2);
            draw = r.IsDBNull(3) ? null : r.GetInt32(3); shuffle = r.GetBoolean(4);
            maxAttempts = r.GetInt32(5); used = r.GetInt32(6);
        }
        await DemandCourseAccess(c, user, course, staff, ct);
        if (!staff)
        {
            await using var prerequisite = Database.Command(c, """
                SELECT a.prerequisite_lesson_id IS NULL OR EXISTS(SELECT 1 FROM saai.lessons l WHERE l.id=a.prerequisite_lesson_id AND l.archived)
                OR EXISTS(SELECT 1 FROM saai.lesson_progress p JOIN saai.enrollments e ON e.user_id=p.user_id AND e.course_id=a.course_id
                    WHERE p.user_id=$2 AND p.lesson_id=a.prerequisite_lesson_id AND p.learning_cycle=e.learning_cycle)
                FROM saai.assessments a WHERE a.id=$1
                """, id, user);
            if (!(bool)(await prerequisite.ExecuteScalarAsync(ct))!) throw new BusinessException("Conclua as atividades anteriores para acessar esta avaliação.", 403);
        }
        // Equipe vê as questões ativas, sem gabarito. Aluno vê só as sorteadas na sessão aberta, na ordem da sessão;
        // com embaralhamento, a ordem das alternativas é fixa por sessão (hash), estável entre recarregamentos.
        await using var cmd = Database.Command(c, staff
            ? """
              SELECT q.id,q.prompt,o.id,o.text,q.image_path,q.image_alt FROM saai.questions q
              JOIN saai.question_options o ON o.question_id=q.id WHERE q.assessment_id=$1 AND NOT q.archived AND $2::uuid IS NOT NULL
              ORDER BY q.position,o.position NULLS LAST,o.id
              """
            : """
              SELECT q.id,q.prompt,o.id,o.text,q.image_path,q.image_alt
              FROM saai.assessment_sessions s JOIN saai.assessment_session_questions sq ON sq.session_id=s.id
              JOIN saai.questions q ON q.id=sq.question_id JOIN saai.question_options o ON o.question_id=q.id
              JOIN saai.assessments a ON a.id=s.assessment_id
              WHERE s.assessment_id=$1 AND s.user_id=$2 AND s.closed_at IS NULL
              ORDER BY sq.position,CASE WHEN a.shuffle_options THEN md5(s.id::text||o.id::text) END,o.position NULLS LAST,o.id
              """, id, user);
        await using var rows = await cmd.ExecuteReaderAsync(ct);
        List<QuestionDto> questions = [];
        while (await rows.ReadAsync(ct))
        {
            var questionId = rows.GetGuid(0);
            var question = questions.LastOrDefault();
            if (question is null || question.Id != questionId)
            {
                question = new(questionId, rows.GetString(1), new List<OptionDto>(), rows.IsDBNull(4) ? null : rows.GetString(4), rows.IsDBNull(5) ? null : rows.GetString(5));
                questions.Add(question);
            }
            ((List<OptionDto>)question.Options).Add(new(rows.GetGuid(2), rows.GetString(3)));
        }
        return new(id, course, title, questions, duration, draw, shuffle, maxAttempts, used);
    }, ct);

    public Task<Guid> CreateAssessment(Guid actor, Guid course, AssessmentInput input, CancellationToken ct) => db.Write(actor, async c =>
    {
        await DemandManage(c, actor, course, ct);
        await using var create = Database.Command(c,
            "INSERT INTO saai.assessments(course_id,title,time_limit_minutes,draw_count,shuffle_options,max_attempts) VALUES($1,$2,$3,$4::integer,$5,$6) RETURNING id",
            course, input.Title.Trim(), input.TimeLimitMinutes, (object?)input.DrawCount ?? DBNull.Value, input.ShuffleOptions, input.MaxAttempts);
        var assessment = (Guid)(await create.ExecuteScalarAsync(ct))!;
        foreach (var question in input.Questions) await CallSaveQuestion(c, assessment, null, question, ct);
        return assessment;
    }, ct);

    public Task ConfigureAssessment(Guid actor, Guid assessment, AssessmentConfigInput input, CancellationToken ct) => db.Write(actor, async c =>
    {
        await DemandManage(c, actor, await AssessmentCourse(c, assessment, ct), ct);
        await using var cmd = Database.Command(c, "CALL saai.sp_configure_assessment($1,$2,$3,$4::integer,$5,$6)",
            assessment, input.Title.Trim(), input.TimeLimitMinutes, (object?)input.DrawCount ?? DBNull.Value, input.ShuffleOptions, input.MaxAttempts);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task<QuestionBankDto?> QuestionBank(Guid actor, Guid assessment, CancellationToken ct) => db.Read<QuestionBankDto?>(async c =>
    {
        Guid course; string title; int duration; int? draw; bool shuffle; int maxAttempts;
        await using (var find = Database.Command(c, "SELECT course_id,title,time_limit_minutes,draw_count,shuffle_options,max_attempts FROM saai.assessments WHERE id=$1", assessment))
        {
            await using var r = await find.ExecuteReaderAsync(ct);
            if (!await r.ReadAsync(ct)) return null;
            course = r.GetGuid(0); title = r.GetString(1); duration = r.GetInt32(2);
            draw = r.IsDBNull(3) ? null : r.GetInt32(3); shuffle = r.GetBoolean(4); maxAttempts = r.GetInt32(5);
        }
        await DemandManage(c, actor, course, ct);
        await using var cmd = Database.Command(c, """
            SELECT q.id,q.prompt,q.explanation,q.position,q.version,q.image_path,o.id,o.text,o.is_correct
            FROM saai.questions q JOIN saai.question_options o ON o.question_id=q.id
            WHERE q.assessment_id=$1 AND NOT q.archived ORDER BY q.position,o.position NULLS LAST,o.id
            """, assessment);
        await using var rows = await cmd.ExecuteReaderAsync(ct);
        List<BankQuestionDto> questions = [];
        while (await rows.ReadAsync(ct))
        {
            var questionId = rows.GetGuid(0);
            var question = questions.LastOrDefault();
            if (question is null || question.Id != questionId)
            {
                question = new(questionId, rows.GetString(1), rows.IsDBNull(2) ? null : rows.GetString(2), rows.GetInt32(3), rows.GetInt32(4),
                    new List<BankOptionDto>(), rows.IsDBNull(5) ? null : rows.GetString(5));
                questions.Add(question);
            }
            ((List<BankOptionDto>)question.Options).Add(new(rows.GetGuid(6), rows.GetString(7), rows.GetBoolean(8)));
        }
        return new(assessment, course, title, duration, draw, shuffle, questions, maxAttempts);
    }, ct);

    public Task<Guid> SaveQuestion(Guid actor, Guid? assessment, Guid? replaces, QuestionInput input, CancellationToken ct) => db.Write(actor, async c =>
    {
        var target = assessment ?? await QuestionAssessment(c, replaces!.Value, ct);
        await DemandManage(c, actor, await AssessmentCourse(c, target, ct), ct);
        return await CallSaveQuestion(c, target, replaces, input, ct);
    }, ct);

    public Task ArchiveQuestion(Guid actor, Guid question, CancellationToken ct) => db.Write(actor, async c =>
    {
        await DemandManage(c, actor, await AssessmentCourse(c, await QuestionAssessment(c, question, ct), ct), ct);
        await using var cmd = Database.Command(c, "CALL saai.sp_archive_question($1)", question);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    private static async Task<Guid> CallSaveQuestion(NpgsqlConnection c, Guid assessment, Guid? replaces, QuestionInput input, CancellationToken ct)
    {
        var options = JsonSerializer.Serialize(input.Options.Select(o => new { text = o.Text.Trim(), correct = o.Correct }));
        await using var cmd = Database.Command(c, "CALL saai.sp_save_question($1,$2::uuid,$3,$4,$5::jsonb,NULL::uuid)",
            assessment, (object?)replaces ?? DBNull.Value, input.Prompt.Trim(), input.Explanation?.Trim() ?? "", options);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        await r.ReadAsync(ct);
        return r.GetGuid(0);
    }

    private static async Task<Guid> AssessmentCourse(NpgsqlConnection c, Guid assessment, CancellationToken ct)
    {
        await using var cmd = Database.Command(c, "SELECT course_id FROM saai.assessments WHERE id=$1", assessment);
        return await cmd.ExecuteScalarAsync(ct) as Guid? ?? throw new BusinessException("Avaliação não encontrada.", 404);
    }

    private static async Task<Guid> QuestionAssessment(NpgsqlConnection c, Guid question, CancellationToken ct)
    {
        await using var cmd = Database.Command(c, "SELECT assessment_id FROM saai.questions WHERE id=$1", question);
        return await cmd.ExecuteScalarAsync(ct) as Guid? ?? throw new BusinessException("Questão não encontrada.", 404);
    }

    public Task<AttemptDto> Submit(Guid user, Guid assessment, SubmitAttemptRequest input, CancellationToken ct) => db.Write(user, async c =>
    {
        var json = JsonSerializer.Serialize(input.Answers, new JsonSerializerOptions(JsonSerializerDefaults.Web));
        Guid attempt;
        await using (var cmd = Database.Command(c, "CALL saai.sp_submit_timed_assessment($1,$2,$3,$4::jsonb,NULLIF($5,'')::uuid,NULL::uuid)", user, assessment, input.OperationId, json, input.SessionId?.ToString() ?? ""))
        {
            await using var r = await cmd.ExecuteReaderAsync(ct);
            await r.ReadAsync(ct); attempt = r.GetGuid(0);
        }
        AttemptDto result;
        await using (var find = Database.Command(c, "SELECT id,assessment_id,score,submitted_at FROM saai.attempts WHERE id=$1", attempt))
        {
            await using var row = await find.ExecuteReaderAsync(ct);
            await row.ReadAsync(ct);
            result = MapAttempt(row);
        }
        // A correção comentada sai só depois do envio, e só para as questões sorteadas desta tentativa.
        await using var review = Database.Command(c, "SELECT question_id,selected_option_id,correct_option_id,explanation FROM saai.fn_attempt_review($1,$2)", user, attempt);
        await using var items = await review.ExecuteReaderAsync(ct);
        List<ReviewItemDto> list = [];
        while (await items.ReadAsync(ct))
        {
            Guid? selected = items.IsDBNull(1) ? null : items.GetGuid(1);
            list.Add(new(items.GetGuid(0), selected, items.GetGuid(2), selected == items.GetGuid(2), items.IsDBNull(3) ? null : items.GetString(3)));
        }
        return result with { Review = list };
    }, ct);

    private static AttemptDto MapAttempt(NpgsqlDataReader r) => new(r.GetGuid(0), r.GetGuid(1), r.GetDecimal(2), r.GetFieldValue<DateTimeOffset>(3));
    public Task<IReadOnlyList<AttemptDto>> Attempts(Guid user, CancellationToken ct, int limit = 100) => db.Read<IReadOnlyList<AttemptDto>>(async c =>
    {
        await using var cmd = Database.Command(c, "SELECT id,assessment_id,score,submitted_at FROM saai.attempts WHERE user_id=$1 ORDER BY submitted_at DESC LIMIT $2", user, limit);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<AttemptDto> result = [];
        while (await r.ReadAsync(ct)) result.Add(MapAttempt(r));
        return result;
    }, ct);

    public Task<IReadOnlyList<ReportDto>> Reports(int page, CancellationToken ct, Guid? actor = null) => db.Read<IReadOnlyList<ReportDto>>(async c =>
    {
        await using var cmd = Database.Command(c, "SELECT * FROM saai.fn_management_report($2,50,$1)", (page - 1) * 50, actor ?? Guid.Empty);
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        List<ReportDto> result = [];
        while (await reader.ReadAsync(ct)) result.Add(new(reader.GetGuid(0),reader.GetString(1),reader.GetInt64(2),reader.GetDecimal(3),reader.IsDBNull(4)?null:reader.GetDecimal(4)));
        return result;
    }, ct);
}
