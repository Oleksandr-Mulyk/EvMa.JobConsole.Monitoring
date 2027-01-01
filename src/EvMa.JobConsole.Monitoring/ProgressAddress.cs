namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressAddress(OperationReference Operation, ProgressIndicatorId IndicatorId,
        long IndicatorGeneration, AttemptId? AttemptId = null, long? AttemptGeneration = null,
        StageId? StageId = null, long? StageGeneration = null)
{
    public static ProgressAddress ForOperation(OperationReference operation, ProgressIndicatorId indicatorId,
        long indicatorGeneration) => throw new NotImplementedException();
    public static ProgressAddress ForAttempt(OperationReference operation, AttemptId attemptId,
        long attemptGeneration, ProgressIndicatorId indicatorId,
        long indicatorGeneration) => throw new NotImplementedException();
    public static ProgressAddress ForStage(OperationReference operation, StageId stageId, long stageGeneration,
        ProgressIndicatorId indicatorId, long indicatorGeneration) => throw new NotImplementedException();
}
