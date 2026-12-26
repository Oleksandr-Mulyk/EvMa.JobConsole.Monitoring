namespace EvMa.JobConsole.Monitoring;

public class DefaultRetentionPolicy : IRetentionPolicy
{
    public DefaultRetentionPolicy() => throw new NotImplementedException();
    public virtual bool CanRemove(OperationSnapshot operation, DateTimeOffset now, TimeSpan? retentionPeriod,
        bool capacityPressure) => throw new NotImplementedException();
}
