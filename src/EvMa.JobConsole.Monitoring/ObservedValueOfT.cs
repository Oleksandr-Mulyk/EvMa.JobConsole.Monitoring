using System.Diagnostics.CodeAnalysis;

namespace EvMa.JobConsole.Monitoring;

public sealed record ObservedValue<T>
{
    private ObservedValue() => throw new NotImplementedException();
    public bool HasValue => throw new NotImplementedException();
    public T? Value => throw new NotImplementedException();
    public ObservationInfo Observation => throw new NotImplementedException();
    public bool TryGetValue([MaybeNullWhen(false)] out T value) => throw new NotImplementedException();
    public static ObservedValue<T> Known(T value, ObservationInfo observation) => throw new NotImplementedException();
    public static ObservedValue<T> Unknown(ObservationInfo observation) => throw new NotImplementedException();
}
