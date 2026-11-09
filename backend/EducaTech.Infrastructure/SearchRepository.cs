using EducaTech.Application;
using Npgsql;

namespace EducaTech.Infrastructure;

// Busca por título, sem diferenciar maiúsculas e acentos (saai.fn_search_key), com os mesmos filtros de acesso das telas:
// disciplinas publicadas ou gerenciáveis; atividades não arquivadas de disciplinas em que o aluno está matriculado
// (publicadas) ou que o usuário gerencia; tópicos do fórum de quem participa, ocultos só para a equipe da disciplina.
public sealed class SearchRepository(Database db) : ISearchRepository
{
    private static string Match(string column) => $@"saai.fn_search_key({column}) LIKE '%'||saai.fn_search_key($2)||'%' ESCAPE '\'";

    public Task<SearchResultDto> Search(Guid actor, string pattern, int limit, CancellationToken ct) => db.Read(async c =>
    {
        List<SearchCourseHit> courses = [];
        await using (var cmd = Database.Command(c, $"""
            SELECT c.id,c.title,c.color,c.icon FROM saai.courses c
            WHERE {Match("c.title")} AND (c.published OR saai.fn_can_manage_course($1,c.id))
            ORDER BY c.title,c.id LIMIT $3
            """, actor, pattern, limit))
        {
            await using var r = await cmd.ExecuteReaderAsync(ct);
            while (await r.ReadAsync(ct)) courses.Add(new(r.GetGuid(0), r.GetString(1), r.GetString(2), r.GetString(3)));
        }
        await using var lessons = Database.Command(c, $"""
            SELECT l.id,c.id,c.title,l.title FROM saai.lessons l
            JOIN saai.modules m ON m.id=l.module_id JOIN saai.courses c ON c.id=m.course_id
            WHERE NOT l.archived AND {Match("l.title")}
                AND (saai.fn_can_manage_course($1,c.id)
                    OR (c.published AND EXISTS(SELECT 1 FROM saai.enrollments e WHERE e.course_id=c.id AND e.user_id=$1)))
            ORDER BY l.title,c.title,l.id LIMIT $3
            """, actor, pattern, limit);
        await using var topics = Database.Command(c, $"""
            SELECT t.id,c.id,c.title,t.title FROM saai.forum_topics t JOIN saai.courses c ON c.id=t.course_id
            WHERE {Match("t.title")} AND saai.fn_forum_member($1,c.id)
                AND (t.hidden_at IS NULL OR saai.fn_can_manage_course($1,c.id))
            ORDER BY t.last_post_at DESC,t.id LIMIT $3
            """, actor, pattern, limit);
        return new SearchResultDto(courses, await Items(lessons, ct), await Items(topics, ct));
    }, ct);

    private static async Task<IReadOnlyList<SearchItemHit>> Items(NpgsqlCommand cmd, CancellationToken ct)
    {
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<SearchItemHit> result = [];
        while (await r.ReadAsync(ct)) result.Add(new(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetString(3)));
        return result;
    }
}
