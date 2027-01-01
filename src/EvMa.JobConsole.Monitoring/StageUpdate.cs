using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public record StageUpdate
{
    public required StageId Id { get; init; }
    public long? Generation { get; init; }
    public bool BeginNewStage { get; init; }
    public bool Remove { get; init; }
    public ValueUpdate<string?> Name { get; init; }
    public ValueUpdate<OperationState> State { get; init; }
    public ValueUpdate<string?> Message { get; init; }
    public TimingUpdate? Timing { get; init; }
    public ImmutableArray<ProgressUpdate> Progress { get; init; }
}
