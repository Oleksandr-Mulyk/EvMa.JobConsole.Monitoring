namespace EvMa.JobConsole.Monitoring;

public sealed record TimingSnapshot
(ObservedValue<DateTimeOffset?> StartedAt, ObservedValue<DateTimeOffset?> EndedAt, TimeSpan? Duration)
;
