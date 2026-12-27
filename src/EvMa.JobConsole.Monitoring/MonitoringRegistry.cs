using System.Collections.Immutable;
using Microsoft.Extensions.Logging;

namespace EvMa.JobConsole.Monitoring;

public class MonitoringRegistry : IMonitoringRegistry
{
    public MonitoringRegistry(MonitoringOptions? options = null, MonitoringPolicies? policies = null,
        TimeProvider? timeProvider = null,
        ILogger<MonitoringRegistry>? logger = null) => throw new NotImplementedException();
    public MonitoringResult<OperationSnapshot> Register(OperationRegistration registration)
        => throw new NotImplementedException();
    public MonitoringResult Unregister(OperationReference operation) => throw new NotImplementedException();
    public MonitoringResult<OperationSnapshot> Update(OperationId operationId,
        OperationUpdate update) => throw new NotImplementedException();
    public OperationSnapshot? Find(OperationId operationId) => throw new NotImplementedException();
    public OperationSnapshot? Find(ExternalOperationId externalId) => throw new NotImplementedException();
    public RegistrySnapshot CaptureSnapshot() => throw new NotImplementedException();
    public OperationQueryResult Query(OperationQuery query) => throw new NotImplementedException();
    public MonitoringResult<IMonitoringSubscription> Subscribe(MonitoringSubscriptionOptions options)
        => throw new NotImplementedException();
    public MonitoringResult<Guid> RegisterSource(SourceRegistration registration)
        => throw new NotImplementedException();
    public MonitoringResult UnregisterSource(SourceId sourceId,
        Guid sourceEpoch) => throw new NotImplementedException();
    public MonitoringResult SetObservationLost(OperationId operationId,
        SourceUpdateContext context) => throw new NotImplementedException();
    public MonitoringResult<OperationSnapshot> SetAuthorities(OperationReference operation,
        ImmutableArray<SourceAuthority> authorities) => throw new NotImplementedException();
    public ValueTask<MonitoringResult<OperationSnapshot>> ResynchronizeAsync(OperationReference operation,
        IMonitoringSource source, CancellationToken cancellationToken = default) => throw new NotImplementedException();
    public async ValueTask DisposeAsync()
    {
        await DisposeAsyncCore().ConfigureAwait(false);
        GC.SuppressFinalize(this);
    }
    protected virtual ValueTask DisposeAsyncCore() => throw new NotImplementedException();
}
