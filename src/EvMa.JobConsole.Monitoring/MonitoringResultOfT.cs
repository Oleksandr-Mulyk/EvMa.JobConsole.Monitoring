using System.Diagnostics.CodeAnalysis;

namespace EvMa.JobConsole.Monitoring;

public sealed record MonitoringResult<T>
{
    private MonitoringResult() => throw new NotImplementedException();
    public bool IsSuccess => throw new NotImplementedException();
    public bool HasChanged => throw new NotImplementedException();
    public T? Value => throw new NotImplementedException();
    public bool TryGetValue([MaybeNullWhen(false)] out T value) => throw new NotImplementedException();
    public MonitoringError? Error => throw new NotImplementedException();
    // Intentional type-specific factory method.
#pragma warning disable CA1000
    public static MonitoringResult<T> Success(T value, bool hasChanged = false) => throw new NotImplementedException();
#pragma warning restore CA1000
    // Intentional type-specific factory method.
#pragma warning disable CA1000
    public static MonitoringResult<T> Rejected(MonitoringError error) => throw new NotImplementedException();
#pragma warning restore CA1000
}
