namespace EvMa.JobConsole.Monitoring;

public sealed record MonitoringChange
(MonitoringChangeKind Kind, OperationReference Operation, OperationSnapshot? Snapshot)
;
