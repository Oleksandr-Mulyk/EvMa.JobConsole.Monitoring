namespace EvMa.JobConsole.Monitoring;

public class DefaultEtaEstimationPolicy : IEtaEstimationPolicy
{
    public DefaultEtaEstimationPolicy() => throw new NotImplementedException();
    public virtual TimeSpan? EstimateRemaining(ProgressValue progress,
        double? ratePerSecond) => throw new NotImplementedException();
}
