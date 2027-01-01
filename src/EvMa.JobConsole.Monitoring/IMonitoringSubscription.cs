namespace EvMa.JobConsole.Monitoring;

public interface IMonitoringSubscription : IAsyncDisposable
{
    long Generation { get; }
    RegistrySnapshot? InitialSnapshot { get; }
    IAsyncEnumerable<MonitoringBatch> ReadAllAsync(CancellationToken cancellationToken = default);
    ValueTask<RegistrySnapshot> ResynchronizeAsync(CancellationToken cancellationToken = default);
}
