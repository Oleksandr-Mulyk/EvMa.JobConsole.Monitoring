using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record OperationQueryResult
(long RegistryRevision, int TotalCount, ImmutableArray<OperationSnapshot> Operations)
;
