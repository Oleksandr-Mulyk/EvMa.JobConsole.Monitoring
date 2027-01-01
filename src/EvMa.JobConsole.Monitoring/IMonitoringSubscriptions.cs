namespace EvMa.JobConsole.Monitoring;

public interface IMonitoringSubscriptions
{
    MonitoringResult<IMonitoringSubscription> Subscribe(MonitoringSubscriptionOptions options);
}
