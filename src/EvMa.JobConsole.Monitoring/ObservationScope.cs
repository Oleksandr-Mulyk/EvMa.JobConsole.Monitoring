namespace EvMa.JobConsole.Monitoring;

public sealed record ObservationScope
(ObservationAspect Aspect, string? Key = null, AttemptId? AttemptId = null, StageId? StageId = null,
        ProgressIndicatorId? IndicatorId = null)
;
