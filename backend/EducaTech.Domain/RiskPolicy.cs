namespace EducaTech.Domain;

// Indicadores de risco de abandono ou reprovação (requisito do PIM III: análise de dados).
// Decisão do grupo: regra estatística simples e explicável, sem aprendizado de máquina. Cada ponto
// somado tem um motivo legível, para a equipe agir e para o aluno poder pedir revisão (LGPD, art. 20).
public enum RiskLevel { Low, Medium, High }

// Dados de um aluno numa disciplina. Score e Attendance de 0 a 100; null quando ainda não existem.
public sealed record RiskFactors(decimal Progress, int DaysEnrolled, int DaysInactive, decimal? Score, decimal? Attendance);

public sealed record RiskAssessment(int Points, RiskLevel Level, IReadOnlyList<string> Reasons);

public sealed class RiskPolicy(GradingPolicy grading)
{
    public const int InactiveWarningDays = 7;
    public const int InactiveCriticalDays = 14;
    public const int SlowStartDays = 14;
    public const decimal SlowStartProgress = 25m;
    public const decimal MinimumAttendance = 75m;
    public const int MediumFrom = 30;
    public const int HighFrom = 60;

    public RiskAssessment Evaluate(RiskFactors factors)
    {
        var passing = factors.Score is not { } score || grading.IsPassing(score);
        // Disciplina concluída e sem nota abaixo do mínimo: não há o que acompanhar.
        if (factors.Progress >= 100m && passing)
            return new(0, RiskLevel.Low, ["Disciplina concluída."]);

        var points = 0;
        List<string> reasons = [];
        if (factors.DaysInactive >= InactiveCriticalDays)
        {
            points += 35;
            reasons.Add($"{factors.DaysInactive} dias sem atividade.");
        }
        else if (factors.DaysInactive >= InactiveWarningDays)
        {
            points += 20;
            reasons.Add($"{factors.DaysInactive} dias sem atividade.");
        }
        if (factors.DaysEnrolled >= SlowStartDays && factors.Progress < SlowStartProgress)
        {
            points += 25;
            reasons.Add($"Progresso de {factors.Progress:0.#}% após {factors.DaysEnrolled} dias de matrícula.");
        }
        if (!passing)
        {
            points += 25;
            reasons.Add($"Nota {factors.Score!.Value / 10m:0.0} de 10, abaixo do mínimo para aprovação.");
        }
        if (factors.Attendance is { } attendance && attendance < MinimumAttendance)
        {
            points += 15;
            reasons.Add($"Frequência de {attendance:0.#}%, abaixo de {MinimumAttendance:0}%.");
        }
        points = Math.Min(points, 100);
        var level = points >= HighFrom ? RiskLevel.High : points >= MediumFrom ? RiskLevel.Medium : RiskLevel.Low;
        return new(points, level, reasons);
    }
}
