namespace EvMa.JobConsole.Monitoring;

public interface IOperationRegistration
{
    MonitoringResult<OperationSnapshot> Register(OperationRegistration registration);
    MonitoringResult Unregister(OperationReference operation);
}
