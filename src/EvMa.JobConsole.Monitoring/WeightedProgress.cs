namespace EvMa.JobConsole.Monitoring;

public sealed record WeightedProgress
(ProgressAddress Address, ObservedValue<ProgressValue> Observation, double Weight)
;
