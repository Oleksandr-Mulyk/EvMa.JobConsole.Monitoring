namespace EvMa.JobConsole.Monitoring;

public class DefaultNotificationPolicy : INotificationPolicy
{
    public DefaultNotificationPolicy() => throw new NotImplementedException();
    public virtual TimeSpan GetDelay(MonitoringBatch batch, TimeSpan minimumInterval,
        TimeSpan? elapsedSinceLastDelivery) => throw new NotImplementedException();
}
