namespace EvMa.JobConsole.Monitoring;

public interface ISourceRegistration
{
    MonitoringResult<Guid> RegisterSource(SourceRegistration registration);
    MonitoringResult UnregisterSource(SourceId sourceId, Guid sourceEpoch);
}
