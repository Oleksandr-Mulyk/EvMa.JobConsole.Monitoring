namespace EvMa.JobConsole.Monitoring;

public sealed record ObservationInfo
{
    public required ObservationStatus Status { get; init; }
    public SourceId? SourceId { get; init; }
    public DateTimeOffset? ObservedAt { get; init; }
    public DateTimeOffset? ReceivedAt { get; init; }
    public DateTimeOffset? ConfirmedAt { get; init; }
}
