using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public interface IRateEstimationPolicy
{
    double? EstimateRate(ImmutableArray<ProgressSample> samples);
}
