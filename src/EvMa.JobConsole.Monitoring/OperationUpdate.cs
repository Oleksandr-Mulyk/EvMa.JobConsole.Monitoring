using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public record OperationUpdate
{
    public required SourceUpdateContext Context { get; init; }
    public bool IsFullSourceSnapshot { get; init; }
    public ImmutableArray<ObservationConfirmation> Reconfirm { get; init; }
    public ValueUpdate<OperationState> State { get; init; }
    public TimingUpdate? Timing { get; init; }
    public ValueUpdate<string?> Name { get; init; }
    public ValueUpdate<string?> Description { get; init; }
    public ValueUpdate<string?> Message { get; init; }
    public ValueUpdate<string?> OperationType { get; init; }
    public ValueUpdate<string?> DefinitionVersion { get; init; }
    public ValueUpdate<OperationId?> PreviousOperationId { get; init; }
    public ValueUpdate<OperationReference?> Parent { get; init; }
    public ValueUpdate<ImmutableHashSet<ExternalOperationId>> ExternalIds { get; init; }
    public ValueUpdate<ImmutableHashSet<CorrelationId>> CorrelationIds { get; init; }
    public ValueUpdate<ImmutableHashSet<string>> Categories { get; init; }
    public ValueUpdate<ImmutableHashSet<string>> Groups { get; init; }
    public ImmutableDictionary<string, ValueUpdate<MetadataValue?>>? Metadata { get; init; }
    public ValueUpdate<OperationResultDescription?> Result { get; init; }
    public ValueUpdate<OperationErrorDescription?> Error { get; init; }
    public ValueUpdate<StageId?> CurrentStageId { get; init; }
    public ValueUpdate<AttemptUpdate> Attempt { get; init; }
    public ImmutableArray<StageUpdate> Stages { get; init; }
    public ImmutableArray<ProgressUpdate> Progress { get; init; }
    public ImmutableDictionary<ProgressIndicatorId,
        ValueUpdate<ProgressAggregationDefinition>>? Aggregations
    { get; init; }
}
