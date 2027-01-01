namespace EvMa.JobConsole.Monitoring;

public interface IOperationUpdates
{
    MonitoringResult<OperationSnapshot> Update(OperationId operationId, OperationUpdate update);
}
