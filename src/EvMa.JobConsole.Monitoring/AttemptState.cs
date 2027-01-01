namespace EvMa.JobConsole.Monitoring;

public readonly record struct AttemptState(string Value)
{
    public static AttemptState Pending => throw new NotImplementedException();
    public static AttemptState Running => throw new NotImplementedException();
    public static AttemptState Succeeded => throw new NotImplementedException();
    public static AttemptState Failed => throw new NotImplementedException();
    public static AttemptState Canceled => throw new NotImplementedException();
}
