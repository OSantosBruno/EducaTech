using System.Data;
using EducaTech.Application;
using EducaTech.Domain;
using Npgsql;

namespace EducaTech.Infrastructure;

public sealed class AttachmentRepository(Database db) : IAttachmentRepository
{
    public Task<AttachmentListDto> List(Guid actor, Guid lesson, int page, CancellationToken ct) => db.Read(async c =>
    {
        await using var transaction = await c.BeginTransactionAsync(IsolationLevel.RepeatableRead, ct);
        await using (var readOnly = Database.Command(c, "SET TRANSACTION READ ONLY"))
            await readOnly.ExecuteNonQueryAsync(ct);
        var canManage = await DemandLesson(c, actor, lesson, false, false, ct);
        List<LessonAttachmentDto> items = [];
        await using (var command = Database.Command(c, """
            SELECT id,lesson_id,file_name,byte_length,archived,created_at
            FROM saai.lesson_attachments WHERE lesson_id=$1 AND ($2 OR NOT archived)
            ORDER BY created_at DESC,id LIMIT 50 OFFSET $3
            """, lesson, canManage, (page - 1) * 50))
        await using (var reader = await command.ExecuteReaderAsync(ct))
            while (await reader.ReadAsync(ct))
                items.Add(new LessonAttachmentDto(reader.GetGuid(0), reader.GetGuid(1), reader.GetString(2), reader.GetInt32(3),
                    reader.GetBoolean(4), reader.GetFieldValue<DateTimeOffset>(5)));
        await transaction.CommitAsync(ct);
        return new AttachmentListDto(canManage, items);
    }, ct);

    public Task DemandUpload(Guid actor, Guid lesson, CancellationToken ct) => db.Read(async c =>
        await DemandLesson(c, actor, lesson, true, true, ct), ct);

    public Task<Guid> Create(Guid actor, Guid lesson, string fileName, byte[] content, CancellationToken ct) => db.Write(actor, async c =>
    {
        await DemandLesson(c, actor, lesson, true, true, ct);
        await using var command = Database.Command(c, "CALL saai.sp_attachment_create($1,$2,$3,$4,$5)",
            actor, lesson, fileName, content, Guid.NewGuid());
        await using var reader = await command.ExecuteReaderAsync(ct);
        await reader.ReadAsync(ct);
        return reader.GetGuid(0);
    }, ct);

    public Task<AttachmentContent> Content(Guid actor, Guid attachment, CancellationToken ct) => db.Read(async c =>
    {
        var target = await Target(c, attachment, ct);
        var canManage = await DemandLesson(c, actor, target.Lesson, false, false, ct);
        if (!canManage && target.Archived) throw new BusinessException("Anexo não encontrado.", 404);
        // A função revalida o acesso no mesmo comando que lê o bytea; a conta da API não tem SELECT no blob.
        await using var command = Database.Command(c, "SELECT file_name,content FROM saai.fn_attachment_content($1,$2)", actor, attachment);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Anexo não encontrado.", 404);
        return new AttachmentContent(reader.GetString(0), reader.GetFieldValue<byte[]>(1));
    }, ct);

    public Task Archive(Guid actor, Guid attachment, CancellationToken ct) => db.Write(actor, async c =>
    {
        var target = await Target(c, attachment, ct);
        await DemandLesson(c, actor, target.Lesson, true, false, ct);
        await using var command = Database.Command(c, "CALL saai.sp_attachment_archive($1,$2)", actor, attachment);
        return await command.ExecuteNonQueryAsync(ct);
    }, ct);

    private static async Task<(Guid Lesson, bool Archived)> Target(NpgsqlConnection connection, Guid attachment, CancellationToken ct)
    {
        await using var command = Database.Command(connection, "SELECT lesson_id,archived FROM saai.lesson_attachments WHERE id=$1", attachment);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Anexo não encontrado.", 404);
        return (reader.GetGuid(0), reader.GetBoolean(1));
    }

    private static async Task<bool> DemandLesson(NpgsqlConnection connection, Guid actor, Guid lesson, bool staffOnly,
        bool upload, CancellationToken ct)
    {
        await using var command = Database.Command(connection, """
            SELECT u.active,u.role,c.published,l.archived,saai.fn_can_manage_course(u.id,c.id),
                saai.fn_active_enrollment(u.id,c.id),
                saai.fn_lesson_available(u.id,l.id)
            FROM saai.lessons l JOIN saai.modules m ON m.id=l.module_id JOIN saai.courses c ON c.id=m.course_id
            CROSS JOIN saai.users u WHERE l.id=$2 AND u.id=$1
            """, actor, lesson);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Atividade não encontrada.", 404);
        if (!reader.GetBoolean(0)) throw new BusinessException("Conta sem acesso.", 403);
        var canManage = reader.GetBoolean(4);
        if (!canManage)
        {
            if (staffOnly || reader.GetString(1) != "Student")
                throw new BusinessException("Sem permissão para gerenciar esta disciplina.", 403);
            if (reader.GetBoolean(3)) throw new BusinessException("Atividade não encontrada.", 404);
            if (!reader.GetBoolean(2) || !reader.GetBoolean(5) || !reader.GetBoolean(6))
                throw new BusinessException("Atividade indisponível ou matrícula inexistente.", 403);
        }
        if (upload && reader.GetBoolean(3)) throw new BusinessException("Atividade arquivada não aceita novos materiais.", 409);
        return canManage;
    }
}
