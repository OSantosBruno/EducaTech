using EducaTech.Domain;

namespace EducaTech.Application;

public sealed class CohortService(ICohortRepository repository)
{
    public Task<Guid> Create(Guid actor, Guid course, CohortInput input, CancellationToken ct) =>
        repository.Create(actor, course, Guard.Text(input.Title, 160, "Título"), Description(input.Description), ct);

    public Task Update(Guid actor, Guid cohort, CohortInput input, CancellationToken ct) =>
        repository.Update(actor, cohort, Guard.Text(input.Title, 160, "Título"), Description(input.Description), ct);

    private static string Description(string? value)
    {
        if (value is null) throw new BusinessException("Informe a descrição, mesmo que vazia.");
        var description = value.Trim();
        if (description.Length > 2000) throw new BusinessException("Descrição: informe até 2000 caracteres.");
        return description;
    }
}
