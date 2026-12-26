namespace EvMa.JobConsole.Monitoring;

public interface IObservationSynchronization
{
    MonitoringResult SetObservationLost(OperationId operationId, SourceUpdateContext context);
    ValueTask<MonitoringResult<OperationSnapshot>> ResynchronizeAsync(OperationReference operation,
        IMonitoringSource source, CancellationToken cancellationToken = default);
}
