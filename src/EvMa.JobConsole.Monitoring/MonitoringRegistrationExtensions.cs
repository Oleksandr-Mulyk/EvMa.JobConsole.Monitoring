namespace EvMa.JobConsole.Monitoring;

public static class MonitoringRegistrationExtensions
{
    public static MonitoringResult<OperationSnapshot> RegisterLocal(this IOperationRegistration registration,
        OperationId operationId, SourceId sourceId, Guid sourceEpoch, OperationState initialState,
        string? name = null) => throw new NotImplementedException();
}
