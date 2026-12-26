using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public interface IProgressAggregationPolicy
{
    ProgressValue Aggregate(ProgressAddress target, ImmutableArray<WeightedProgress> members);
}
