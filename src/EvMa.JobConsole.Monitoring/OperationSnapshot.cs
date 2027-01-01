using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record OperationSnapshot
{
    public required OperationId Id { get; init; }
    public required Guid RegistrationToken { get; init; }
    public OperationReference Reference => throw new NotImplementedException();
    public required long Revision { get; init; }
    public required DateTimeOffset RegisteredAt { get; init; }
    public required DateTimeOffset CapturedAt { get; init; }
    public required ObservedValue<OperationState> State { get; init; }
    public required bool IsLastKnownStateTerminal { get; init; }
    public required TimingSnapshot Timing { get; init; }
    public required ObservedValue<string?> Name { get; init; }
    public required ObservedValue<string?> Description { get; init; }
    public required ObservedValue<string?> Message { get; init; }
    public required ObservedValue<string?> OperationType { get; init; }
    public required ObservedValue<string?> DefinitionVersion { get; init; }
    public required ObservedValue<OperationId?> PreviousOperationId { get; init; }
    public required ObservedValue<OperationReference?> Parent { get; init; }
    public required ImmutableArray<OperationReference> Children { get; init; }
    public required ObservedValue<ImmutableHashSet<ExternalOperationId>> ExternalIds { get; init; }
    public required ObservedValue<ImmutableHashSet<CorrelationId>> CorrelationIds { get; init; }
    public required ObservedValue<ImmutableHashSet<string>> Categories { get; init; }
    public required ObservedValue<ImmutableHashSet<string>> Groups { get; init; }
    public required ImmutableDictionary<string, ObservedValue<MetadataValue?>> Metadata { get; init; }
    public required ObservedValue<OperationResultDescription?> Result { get; init; }
    public required ObservedValue<OperationErrorDescription?> Error { get; init; }
    public required ObservedValue<StageId?> CurrentStageId { get; init; }
    public required ObservedValue<AttemptId?> CurrentAttemptId { get; init; }
    public AttemptSnapshot? CurrentAttempt { get; init; }
    public required ImmutableDictionary<StageId, StageSnapshot> Stages { get; init; }
    public required ImmutableDictionary<ProgressIndicatorId, ProgressIndicatorSnapshot> Progress { get; init; }
    public required ImmutableDictionary<ProgressIndicatorId, ProgressAggregationDefinition> Aggregations { get; init; }
}
