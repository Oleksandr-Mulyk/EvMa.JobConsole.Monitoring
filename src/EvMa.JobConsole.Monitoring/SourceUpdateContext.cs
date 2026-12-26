namespace EvMa.JobConsole.Monitoring;

public sealed record SourceUpdateContext
(SourceId SourceId, Guid SourceEpoch, Guid RegistrationToken, long? Sequence = null, string? UpdateId = null,
        DateTimeOffset? ObservedAt = null)
;
