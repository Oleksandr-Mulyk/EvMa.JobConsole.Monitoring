namespace EvMa.JobConsole.Monitoring;

public interface INotificationPolicy
{
    TimeSpan GetDelay(MonitoringBatch batch, TimeSpan minimumInterval, TimeSpan? elapsedSinceLastDelivery);
}
