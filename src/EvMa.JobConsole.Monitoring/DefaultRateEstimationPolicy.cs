using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public class DefaultRateEstimationPolicy : IRateEstimationPolicy
{
    public DefaultRateEstimationPolicy() => throw new NotImplementedException();
    public virtual double? EstimateRate(ImmutableArray<ProgressSample> samples) => throw new NotImplementedException();
}
