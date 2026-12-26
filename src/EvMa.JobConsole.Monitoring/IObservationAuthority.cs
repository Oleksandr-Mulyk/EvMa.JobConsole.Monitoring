using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public interface IObservationAuthority
{
    MonitoringResult<OperationSnapshot> SetAuthorities(OperationReference operation,
        ImmutableArray<SourceAuthority> authorities);
}
