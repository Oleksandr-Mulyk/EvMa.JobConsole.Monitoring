using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record RegistrySnapshot
(long Revision, DateTimeOffset CapturedAt, ImmutableArray<OperationSnapshot> Operations)
;
