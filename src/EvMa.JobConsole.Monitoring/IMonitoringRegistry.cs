namespace EvMa.JobConsole.Monitoring;

public interface
IMonitoringRegistry
 : IOperationRegistration, IOperationUpdates, IOperationReader, IMonitoringSubscriptions, IMonitoringSources,
        IAsyncDisposable
{
}
