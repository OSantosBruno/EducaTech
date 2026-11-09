using EducaTech.Application;
using EducaTech.Domain;

namespace EducaTech.Infrastructure;

public sealed class EmailDomainRepository(Database db) : IEmailDomainRepository
{
    public Task<IReadOnlyList<EmailDomainRule>> List(CancellationToken ct) => db.Read<IReadOnlyList<EmailDomainRule>>(async c =>
    {
        await using var cmd = Database.Command(c, "SELECT domain,role FROM saai.email_domains ORDER BY domain");
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<EmailDomainRule> result = [];
        while (await r.ReadAsync(ct)) result.Add(new(r.GetString(0), Enum.Parse<UserRole>(r.GetString(1))));
        return result;
    }, ct);

    public Task Replace(Guid actor, IReadOnlyCollection<EmailDomainRule> rules, CancellationToken ct) => db.Write(actor, async c =>
    {
        // Edições simultâneas da lista são serializadas; a auditoria registra cada domínio alterado.
        await using (var guard = Database.Command(c, "SELECT pg_advisory_xact_lock(918233)")) await guard.ExecuteNonQueryAsync(ct);
        var domains = rules.Select(rule => rule.Domain).ToArray();
        var roles = rules.Select(rule => rule.Role.ToString()).ToArray();
        // Cast para object: sem ele, o array viraria a própria lista de parâmetros (covariância de params).
        await using (var remove = Database.Command(c, "DELETE FROM saai.email_domains WHERE NOT (domain = ANY($1::varchar[]))", (object)domains))
            await remove.ExecuteNonQueryAsync(ct);
        await using var upsert = Database.Command(c, """
            INSERT INTO saai.email_domains(domain,role) SELECT * FROM unnest($1::varchar[],$2::varchar[])
            ON CONFLICT(domain) DO UPDATE SET role=EXCLUDED.role WHERE saai.email_domains.role<>EXCLUDED.role
            """, domains, roles);
        return await upsert.ExecuteNonQueryAsync(ct);
    }, ct);
}
