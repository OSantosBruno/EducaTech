using EducaTech.Application;
using EducaTech.Domain;
using Npgsql;

namespace EducaTech.Infrastructure;

public sealed class UserRepository(Database db) : IUserRepository
{
    private const string Columns = "id,name,email,password_hash,role,active,token_version,pending_approval,email_confirmed_at IS NOT NULL";
    private static User Map(NpgsqlDataReader r) => new(r.GetGuid(0), r.GetString(1), r.GetString(2),
        r.GetString(3), Enum.Parse<UserRole>(r.GetString(4)), r.GetBoolean(5), r.GetInt32(6), r.GetBoolean(7), r.GetBoolean(8));

    public Task<User?> FindByEmail(string email, CancellationToken ct) => Find("email", email, ct);
    public Task<User?> FindById(Guid id, CancellationToken ct) => Find("id", id, ct);
    private Task<User?> Find(string column, object value, CancellationToken ct) => db.Read<User?>(async c =>
    {
        // column é uma constante interna; todos os valores são parametrizados.
        await using var cmd = Database.Command(c, $"SELECT {Columns} FROM saai.users WHERE {column}=$1", value);
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        return await reader.ReadAsync(ct) ? Map(reader) : null;
    }, ct);

    public Task Create(User user, CancellationToken ct, ProfileInput? profile = null) => db.Write(user.Id, async c =>
    {
        // Conta sem confirmação dispara o e-mail de confirmação por trigger, na mesma transação.
        await using var cmd = Database.Command(c,
            "INSERT INTO saai.users(id,name,email,password_hash,role,active,pending_approval,email_confirmed_at) VALUES($1,$2,$3,$4,$5,$6,$7,CASE WHEN $8 THEN now() END)",
            user.Id, user.Name, user.Email, user.PasswordHash, user.Role.ToString(), user.Active, user.PendingApproval, user.EmailConfirmed);
        var result = await cmd.ExecuteNonQueryAsync(ct);
        if (profile is not null) await AcademicRepository.WriteProfile(c, user.Id, profile, ct);
        return result;
    }, ct);

    public Task<IReadOnlyList<UserDto>> List(int page, CancellationToken ct) => db.Read<IReadOnlyList<UserDto>>(async c =>
    {
        // Contas aguardando aprovação aparecem primeiro para a administração.
        await using var cmd = Database.Command(c, $"SELECT {Columns},anonymized_at IS NOT NULL FROM saai.users ORDER BY pending_approval DESC,name,id LIMIT 50 OFFSET $1", (page - 1) * 50);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<UserDto> result = [];
        while (await r.ReadAsync(ct)) result.Add(AuthService.ToDto(Map(r)) with { Anonymized = r.GetBoolean(9) });
        return result;
    }, ct);

    // A regra (autoalteração, revalidação do admin sob lock, revogação de sessões) fica em sp_set_user_access:
    // a conta da aplicação não tem permissão para alterar perfil ou situação diretamente.
    public Task SetAccess(Guid actor, Guid target, UserRole role, bool active, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_set_user_access($1,$2,$3,$4)", actor, target, role.ToString(), active);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    // Regras (quem pode, último administrador, o que é apagado ou substituído) ficam em sp_anonymize_user.
    public Task Anonymize(Guid actor, Guid target, string unusablePasswordHash, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_anonymize_user($1,$2,$3)", actor, target, unusablePasswordHash);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);
}
