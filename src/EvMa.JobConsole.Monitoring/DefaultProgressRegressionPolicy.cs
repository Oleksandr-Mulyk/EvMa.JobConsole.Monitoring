namespace EvMa.JobConsole.Monitoring;

public class DefaultProgressRegressionPolicy : IProgressRegressionPolicy
{
    public DefaultProgressRegressionPolicy(bool allowRegression = false) => throw new NotImplementedException();
    public virtual bool CanRegress(ProgressAddress address, ProgressValue previous,
        ProgressValue nextValue) => throw new NotImplementedException();
}
