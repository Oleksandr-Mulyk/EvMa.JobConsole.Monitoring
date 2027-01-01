namespace EvMa.JobConsole.Monitoring;

public readonly record struct OperationReference
(OperationId Id, Guid RegistrationToken)
;
