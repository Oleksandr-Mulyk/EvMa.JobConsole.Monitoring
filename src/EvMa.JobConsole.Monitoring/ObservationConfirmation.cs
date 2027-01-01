namespace EvMa.JobConsole.Monitoring;

public sealed record ObservationConfirmation
(ObservationScope Scope, long? AttemptGeneration = null, long? StageGeneration = null, long? IndicatorGeneration = null)
;
