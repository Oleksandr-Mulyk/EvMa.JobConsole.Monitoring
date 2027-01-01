namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressEstimate
(double? RatePerSecond, TimeSpan? Remaining, DateTimeOffset EstimatedAt)
;
