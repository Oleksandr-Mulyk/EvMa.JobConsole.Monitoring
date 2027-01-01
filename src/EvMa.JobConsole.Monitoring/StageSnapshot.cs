using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record StageSnapshot
{
    public required StageId Id { get; init; }
    public required long Generation { get; init; }
    public required ObservedValue<string?> Name { get; init; }
    public required ObservedValue<OperationState> State { get; init; }
    public required ObservedValue<string?> Message { get; init; }
    public required TimingSnapshot Timing { get; init; }
    public required ImmutableDictionary<ProgressIndicatorId, ProgressIndicatorSnapshot> Progress { get; init; }
}
