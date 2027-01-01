using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public class WeightedProgressAggregationPolicy : IProgressAggregationPolicy
{
    public WeightedProgressAggregationPolicy(bool ignoreIndeterminate = false) => throw new NotImplementedException();
    public virtual ProgressValue Aggregate(ProgressAddress target,
        ImmutableArray<WeightedProgress> members) => throw new NotImplementedException();
}
