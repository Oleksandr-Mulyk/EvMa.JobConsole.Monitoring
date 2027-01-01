namespace EvMa.JobConsole.Monitoring;

public interface IMonitoringSource
{
    SourceId Id { get; }
    ValueTask<OperationUpdate> ReadCurrentAsync(OperationReference operation,
        CancellationToken cancellationToken = default);
}
