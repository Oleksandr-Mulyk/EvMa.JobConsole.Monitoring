namespace EvMa.JobConsole.Monitoring;

public record MonitoringSubscriptionOptions
{
    public Func<OperationSnapshot, bool>? Filter { get; init; }
    public bool IncludeInitialSnapshot { get; init; } = true;
    public MonitoringDeliveryMode DeliveryMode { get; init; } = MonitoringDeliveryMode.Changes;
    public MonitoringOverflowPolicy OverflowPolicy { get; init; } = MonitoringOverflowPolicy.RequireResynchronization;
    public int? BufferCapacity { get; init; }
    public TimeSpan? MinimumNotificationInterval { get; init; }
}
