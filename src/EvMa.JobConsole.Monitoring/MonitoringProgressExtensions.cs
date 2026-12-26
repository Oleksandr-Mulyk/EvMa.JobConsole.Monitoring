namespace EvMa.JobConsole.Monitoring;

public static class MonitoringProgressExtensions
{
    public static IMonitoringProgress<T> CreateProgress<T>(this IOperationUpdates updates, OperationId operationId,
        Func<T, OperationUpdate> map,
        Action<MonitoringResult<OperationSnapshot>>? onResult = null) => throw new NotImplementedException();
}
