using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressAggregationDefinition
(ImmutableArray<ProgressAggregationMember> Members)
;
