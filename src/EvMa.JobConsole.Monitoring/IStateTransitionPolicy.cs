namespace EvMa.JobConsole.Monitoring;

public interface IStateTransitionPolicy
{
    bool CanTransition(OperationSnapshot operation, OperationState? previous, OperationState next);
    bool CanTransition(OperationSnapshot operation, AttemptState? previous, AttemptState next);
    bool IsTerminal(OperationState state);
    bool IsTerminal(AttemptState state);
}
