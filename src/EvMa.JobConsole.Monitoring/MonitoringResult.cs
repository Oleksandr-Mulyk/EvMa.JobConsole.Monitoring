namespace EvMa.JobConsole.Monitoring;

public sealed record MonitoringResult
{
    private MonitoringResult() => throw new NotImplementedException();
    public bool IsSuccess => throw new NotImplementedException();
    public bool HasChanged => throw new NotImplementedException();
    public MonitoringError? Error => throw new NotImplementedException();
    public static MonitoringResult Success(bool hasChanged = false) => throw new NotImplementedException();
    public static MonitoringResult Rejected(MonitoringError error) => throw new NotImplementedException();
}
