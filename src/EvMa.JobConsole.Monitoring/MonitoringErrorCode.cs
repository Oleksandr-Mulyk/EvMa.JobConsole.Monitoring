namespace EvMa.JobConsole.Monitoring;

public enum MonitoringErrorCode
{
    AlreadyRegistered,
    NotFound,
    UnknownSource,
    UnauthorizedSource,
    StaleUpdate,
    ConflictingUpdate,
    InvalidTransition,
    ProgressRegression,
    InvalidHierarchy,
    InvalidAggregation,
    CapacityExceeded,
    InvalidAttempt,
    ExternalIdConflict,
    ConcurrentChange,
    InvalidUpdate,
    SubscriptionLimitExceeded,
    RevisionExhausted,
}
