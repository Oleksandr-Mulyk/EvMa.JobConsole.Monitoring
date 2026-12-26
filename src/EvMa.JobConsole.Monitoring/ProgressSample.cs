namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressSample
(ProgressValue Value, DateTimeOffset Timestamp)
;
