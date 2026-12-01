using System.Text.RegularExpressions;
using EducaTech.Domain;

namespace EducaTech.Application;

public sealed class DependentService(IDependentRepository repository)
{
    public Task<Guid> Create(Guid owner, DependentInput input, CancellationToken ct) =>
        repository.Create(owner, Name(input.Name), Relationship(input.Relationship), ct);

    public Task Update(Guid owner, Guid id, DependentInput input, CancellationToken ct) =>
        repository.Update(owner, id, Name(input.Name), Relationship(input.Relationship), ct);

    private static string Normalize(string value) => Regex.Replace(value.Trim(), @"\s+", " ");
    private static string Name(string? value) => Guard.Text(value is null ? "" : Normalize(value), 120, "Nome do dependente");
    private static string? Relationship(string? value)
    {
        var normalized = value is null ? "" : Normalize(value);
        if (normalized.Length > 80) throw new BusinessException("Vínculo/parentesco: informe até 80 caracteres.");
        return normalized.Length == 0 ? null : normalized;
    }
}
