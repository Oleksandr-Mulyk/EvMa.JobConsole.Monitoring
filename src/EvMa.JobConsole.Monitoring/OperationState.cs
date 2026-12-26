namespace EvMa.JobConsole.Monitoring;

public readonly record struct OperationState(string Value)
{
    public static OperationState Pending => throw new NotImplementedException();
    public static OperationState Running => throw new NotImplementedException();
    public static OperationState Paused => throw new NotImplementedException();
    public static OperationState Succeeded => throw new NotImplementedException();
    public static OperationState Failed => throw new NotImplementedException();
    public static OperationState Canceled => throw new NotImplementedException();
}
