namespace EvMa.JobConsole.Monitoring;

public record OperationQuery
{
    public Func<OperationSnapshot, bool>? Filter { get; init; }
    public IComparer<OperationSnapshot>? Comparer { get; init; }
    public int Offset { get; init; }
    public int? Limit { get; init; }
}
