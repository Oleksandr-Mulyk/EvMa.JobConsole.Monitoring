namespace EvMa.JobConsole.Monitoring;

public record TimingUpdate
{
    public ValueUpdate<DateTimeOffset?> StartedAt { get; init; }
    public ValueUpdate<DateTimeOffset?> EndedAt { get; init; }
}
