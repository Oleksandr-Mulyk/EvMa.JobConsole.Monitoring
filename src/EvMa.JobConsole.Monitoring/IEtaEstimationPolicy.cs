namespace EvMa.JobConsole.Monitoring;

public interface IEtaEstimationPolicy
{
    TimeSpan? EstimateRemaining(ProgressValue progress, double? ratePerSecond);
}
