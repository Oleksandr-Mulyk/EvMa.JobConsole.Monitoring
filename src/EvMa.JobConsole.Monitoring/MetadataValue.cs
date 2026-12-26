using System.Collections.Immutable;

namespace EvMa.JobConsole.Monitoring;

public sealed record MetadataValue(string TypeName, ImmutableArray<byte> Payload, string Format)
{
    public static MetadataValue Create<T>(T value, string typeName, string format, Func<T,
        ImmutableArray<byte>> encode) => throw new NotImplementedException();
    public T Decode<T>(Func<ImmutableArray<byte>, T> decode) => throw new NotImplementedException();
}
