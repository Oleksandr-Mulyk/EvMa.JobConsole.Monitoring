using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public record OperationRegistration
(OperationId Id, ImmutableArray<SourceAuthority> Authorities, OperationUpdate InitialUpdate)
;
