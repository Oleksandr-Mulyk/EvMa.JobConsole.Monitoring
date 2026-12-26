using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record MonitoringBatch
(MonitoringBatchKind Kind, long Generation, long RegistryRevision, ImmutableArray<MonitoringChange> Changes,
        string? Reason = null)
;
