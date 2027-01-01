namespace EvMa.JobConsole.Monitoring;

public static class MonitoringSubscriptionExtensions
{
    public static MonitoringResult<IMonitoringSubscription> Subscribe(
        this IMonitoringSubscriptions subscriptions,
        OperationReference operation,
        MonitoringSubscriptionOptions? options = null)
        => throw new NotImplementedException();
    public static MonitoringResult<IMonitoringSubscription> SubscribeAll(
        this IMonitoringSubscriptions subscriptions,
        MonitoringSubscriptionOptions? options = null)
        => throw new NotImplementedException();
}
