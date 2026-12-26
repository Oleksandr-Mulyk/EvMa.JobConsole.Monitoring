namespace EvMa.JobConsole.Monitoring;

public record MonitoringOptions
{
    public int? MaximumOperations { get; init; } = 10000;
    public int? MaximumSubscriptions { get; init; } = 128;
    public int? MaximumSources { get; init; } = 256;
    public int? MaximumCollectionEntriesPerOperation { get; init; } = 4096;
    public long? MaximumPayloadBytesPerOperation { get; init; } = 1048576;
    public int SubscriptionBufferCapacity { get; init; } = 256;
    public int DeduplicationCapacityPerSourceOperation { get; init; } = 128;
    public int RateSampleCapacity { get; init; } = 16;
    public TimeSpan? CompletedOperationRetention { get; init; } = null;
    public TimeSpan? DefaultStaleAfter { get; init; } = null;
    public TimeSpan MaintenanceInterval { get; init; } = TimeSpan.FromSeconds(1);
    public TimeSpan MinimumNotificationInterval { get; init; } = TimeSpan.Zero;
}
