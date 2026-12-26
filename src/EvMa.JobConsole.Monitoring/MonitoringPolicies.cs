namespace EvMa.JobConsole.Monitoring;

public record MonitoringPolicies
{
    public IStateTransitionPolicy? StateTransitions { get; init; }
    public IProgressRegressionPolicy? ProgressRegression { get; init; }
    public IProgressAggregationPolicy? ProgressAggregation { get; init; }
    public IRateEstimationPolicy? RateEstimation { get; init; }
    public IEtaEstimationPolicy? EtaEstimation { get; init; }
    public INotificationPolicy? Notifications { get; init; }
    public IRetentionPolicy? Retention { get; init; }
}
