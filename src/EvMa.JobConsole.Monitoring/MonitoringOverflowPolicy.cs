namespace EvMa.JobConsole.Monitoring;

public enum MonitoringOverflowPolicy
{
    RequireResynchronization,
    DropOldest,
    DropNewest,
    TerminateSubscription,
}
