namespace EvMa.JobConsole.Monitoring;

public readonly record struct ValueUpdate<T>
{
    public UpdateKind Kind => throw new NotImplementedException();
    public T? Value => throw new NotImplementedException();
    // Intentional type-specific factory method.
#pragma warning disable CA1000
    public static ValueUpdate<T> Set(T value) => throw new NotImplementedException();
#pragma warning restore CA1000
    // Intentional type-specific factory method.
#pragma warning disable CA1000
    public static ValueUpdate<T> Clear() => throw new NotImplementedException();
#pragma warning restore CA1000
}
