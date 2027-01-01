namespace EvMa.JobConsole.Monitoring;

public interface
IMonitoringProgress<in T>
 : IProgress<T>, IDisposable
{
}
