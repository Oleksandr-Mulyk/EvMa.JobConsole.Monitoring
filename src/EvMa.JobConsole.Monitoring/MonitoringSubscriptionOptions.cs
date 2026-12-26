namespace EvMa.JobConsole.Monitoring;

public record MonitoringSubscriptionOptions
{
    public Func<OperationSnapshot, bool>? Filter { get; init; } = null;
    public bool IncludeInitialSnapshot { get; init; } = true;
    public MonitoringDeliveryMode DeliveryMode { get; init; } = MonitoringDeliveryMode.Changes;
    public MonitoringOverflowPolicy OverflowPolicy { get; init; } = MonitoringOverflowPolicy.RequireResynchronization;
    public int? BufferCapacity { get; init; } = null;
    public TimeSpan? MinimumNotificationInterval { get; init; } = null;
}
