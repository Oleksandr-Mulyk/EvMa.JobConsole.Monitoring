namespace EvMa.JobConsole.Monitoring;

public record SourceRegistration
(SourceId Id, TimeSpan? StaleAfter = null)
;
