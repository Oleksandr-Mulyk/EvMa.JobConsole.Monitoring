namespace EvMa.JobConsole.Monitoring;

public readonly record struct ValueUpdate<T>
{
    public UpdateKind Kind => throw new NotImplementedException();
    public T? Value => throw new NotImplementedException();
    public static ValueUpdate<T> Set(T value) => throw new NotImplementedException();
    public static ValueUpdate<T> Clear() => throw new NotImplementedException();
}
