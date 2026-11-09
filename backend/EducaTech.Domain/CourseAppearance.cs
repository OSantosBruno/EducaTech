namespace EducaTech.Domain;

// Capa da disciplina: cor e ícone escolhidos de listas fixas, iguais na Web, no app e no banco (migração 014).
// Listas fechadas evitam cores sem contraste e ícones inexistentes nos clientes.
public static class CourseAppearance
{
    public const string DefaultColor = "violet";
    public const string DefaultIcon = "book-open";
    public static readonly IReadOnlyList<string> Colors = ["violet", "indigo", "blue", "teal", "green", "amber", "rose", "slate"];
    public static readonly IReadOnlyList<string> Icons = ["book-open", "code-xml", "database", "palette", "cpu", "cloud", "network", "brain"];

    // null = não informado (mantém a atual na edição; padrão na criação). Qualquer outro valor fora da lista é recusado.
    public static string? Color(string? value) =>
        value is null || Colors.Contains(value) ? value : throw new BusinessException("Cor da disciplina inválida.");

    public static string? Icon(string? value) =>
        value is null || Icons.Contains(value) ? value : throw new BusinessException("Ícone da disciplina inválido.");
}
