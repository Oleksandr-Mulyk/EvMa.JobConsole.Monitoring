namespace EvMa.JobConsole.Monitoring;

public static class MonitoringProgressAddressExtensions
{
    public static ProgressAddress GetProgressAddress(this OperationSnapshot snapshot,
        ProgressIndicatorId indicatorId) => throw new NotImplementedException();
    public static ProgressAddress GetAttemptProgressAddress(this OperationSnapshot snapshot,
        ProgressIndicatorId indicatorId) => throw new NotImplementedException();
    public static ProgressAddress GetStageProgressAddress(this OperationSnapshot snapshot, StageId stageId,
        ProgressIndicatorId indicatorId) => throw new NotImplementedException();
}
