namespace EvMa.JobConsole.Monitoring;

public class DefaultStateTransitionPolicy : IStateTransitionPolicy
{
    public DefaultStateTransitionPolicy() => throw new NotImplementedException();
    public virtual bool CanTransition(OperationSnapshot operation, OperationState? previous,
        OperationState next) => throw new NotImplementedException();
    public virtual bool CanTransition(OperationSnapshot operation, AttemptState? previous,
        AttemptState next) => throw new NotImplementedException();
    public virtual bool IsTerminal(OperationState state) => throw new NotImplementedException();
    public virtual bool IsTerminal(AttemptState state) => throw new NotImplementedException();
}
