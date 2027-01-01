namespace EvMa.JobConsole.Monitoring;

public interface IOperationReader
{
    OperationSnapshot? Find(OperationId operationId);
    OperationSnapshot? Find(ExternalOperationId externalId);
    RegistrySnapshot CaptureSnapshot();
    OperationQueryResult Query(OperationQuery query);
}
