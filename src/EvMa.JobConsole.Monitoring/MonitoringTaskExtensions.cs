namespace EvMa.JobConsole.Monitoring;

public static class MonitoringTaskExtensions
{
    public static Task<MonitoringResult<OperationSnapshot>> ObserveAsync(this IOperationUpdates updates,
        OperationId operationId, Task task, Func<Task, OperationUpdate> map) =>
        throw new NotImplementedException();

    public static Task<MonitoringResult<OperationSnapshot>> ObserveAsync(this IOperationUpdates updates,
        OperationId operationId, Task task, Func<Task, OperationUpdate> map,
        CancellationToken cancellationToken) => throw new NotImplementedException();
    public static Task<MonitoringResult<OperationSnapshot>> ObserveAsync<T>(this IOperationUpdates updates,
        OperationId operationId, Task<T> task, Func<Task<T>, OperationUpdate> map) =>
        throw new NotImplementedException();

    public static Task<MonitoringResult<OperationSnapshot>> ObserveAsync<T>(this IOperationUpdates updates,
        OperationId operationId, Task<T> task, Func<Task<T>, OperationUpdate> map,
        CancellationToken cancellationToken) => throw new NotImplementedException();
}
