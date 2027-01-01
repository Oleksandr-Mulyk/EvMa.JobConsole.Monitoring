namespace EvMa.JobConsole.Monitoring;

public interface IRetentionPolicy
{
    bool CanRemove(OperationSnapshot operation, DateTimeOffset now, TimeSpan? retentionPeriod, bool capacityPressure);
}
