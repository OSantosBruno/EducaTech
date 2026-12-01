using EducaTech.Domain;

namespace EducaTech.Application;

public sealed class DiaryService(IDiaryRepository repository)
{
    public Task<Guid> Create(Guid actor, Guid cohort, MeetingInput input, CancellationToken ct) =>
        repository.Create(actor, cohort, StartsAt(input.StartsAt), Guard.Text(input.Title, 160, "Título da aula"),
            Guard.Text(input.Content, 4000, "Conteúdo ministrado"), ct);

    public Task Update(Guid actor, Guid meeting, MeetingInput input, CancellationToken ct) =>
        repository.Update(actor, meeting, StartsAt(input.StartsAt), Guard.Text(input.Title, 160, "Título da aula"),
            Guard.Text(input.Content, 4000, "Conteúdo ministrado"), ct);

    public Task RecordAttendance(Guid actor, Guid meeting, AttendanceBatchInput input, CancellationToken ct)
    {
        if (input.Records is null || input.Records.Count is < 1 or > 100)
            throw new BusinessException("Envie entre 1 e 100 registros de chamada.");
        HashSet<Guid> users = [];
        List<AttendanceEntryInput> records = new(input.Records.Count);
        foreach (var entry in input.Records)
        {
            if (entry is null || entry.UserId == Guid.Empty || entry.Present is null)
                throw new BusinessException("Informe o aluno e sua presença explicitamente.");
            if (!users.Add(entry.UserId)) throw new BusinessException("Envie cada aluno uma única vez no lote.");
            var reason = Guard.Text(entry.Reason, 500, "Justificativa");
            if (reason.Length < 5) throw new BusinessException("Justificativa: informe entre 5 e 500 caracteres.");
            records.Add(entry with { Reason = reason });
        }
        return repository.RecordAttendance(actor, meeting, records, ct);
    }

    private static DateTimeOffset StartsAt(DateTimeOffset? value) =>
        value is null || value == DateTimeOffset.MinValue
            ? throw new BusinessException("Informe a data e o horário da aula.")
            : value.Value.ToUniversalTime();
}
