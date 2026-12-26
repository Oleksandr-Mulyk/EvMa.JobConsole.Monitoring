namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressUpdate
(ProgressIndicatorId Id, ValueUpdate<ProgressValue> Value, long? Generation = null, bool Remove = false)
;
