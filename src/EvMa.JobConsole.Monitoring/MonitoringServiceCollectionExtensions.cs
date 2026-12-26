using Microsoft.Extensions.DependencyInjection;

namespace EvMa.JobConsole.Monitoring;

public static class MonitoringServiceCollectionExtensions
{
    public static IServiceCollection AddJobMonitoring(
        this IServiceCollection services,
        MonitoringOptions? options = null, MonitoringPolicies? policies = null)
        => throw new NotImplementedException();
    public static IServiceCollection AddJobMonitoring<TRegistry>(
        this IServiceCollection services) where TRegistry : class, IMonitoringRegistry
        => throw new NotImplementedException();
}
