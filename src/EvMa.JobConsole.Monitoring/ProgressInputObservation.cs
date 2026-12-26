namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressInputObservation
(ProgressAddress Address, ObservedValue<ProgressValue> Observation)
;
