using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public record AttemptUpdate
{
    public required AttemptId Id { get; init; }
    public long? Generation { get; init; }
    public bool BeginNewAttempt { get; init; }
    public ValueUpdate<AttemptState> State { get; init; }
    public ValueUpdate<string?> Message { get; init; }
    public ValueUpdate<OperationErrorDescription?> Error { get; init; }
    public TimingUpdate? Timing { get; init; }
    public ImmutableArray<ProgressUpdate> Progress { get; init; }
}
