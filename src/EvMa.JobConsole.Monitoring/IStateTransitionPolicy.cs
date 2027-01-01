namespace EvMa.JobConsole.Monitoring;

public interface IStateTransitionPolicy
{
    bool CanTransition(OperationSnapshot operation, OperationState? previous, OperationState nextState);
    bool CanTransition(OperationSnapshot operation, AttemptState? previous, AttemptState nextState);
    bool IsTerminal(OperationState state);
    bool IsTerminal(AttemptState state);
}
