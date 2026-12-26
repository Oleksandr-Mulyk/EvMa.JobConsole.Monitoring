namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressIndicatorSnapshot
(ProgressIndicatorId Id, long Generation, ObservedValue<ProgressValue> Progress, ProgressEstimate? Estimate,
        bool IsAggregated)
;
