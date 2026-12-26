using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record AttemptSnapshot
{
    public required AttemptId Id { get; init; }
    public required long Generation { get; init; }
    public required ObservedValue<AttemptState> State { get; init; }
    public required TimingSnapshot Timing { get; init; }
    public required ObservedValue<string?> Message { get; init; }
    public required ObservedValue<OperationErrorDescription?> Error { get; init; }
    public required ImmutableDictionary<ProgressIndicatorId, ProgressIndicatorSnapshot> Progress { get; init; }
}
