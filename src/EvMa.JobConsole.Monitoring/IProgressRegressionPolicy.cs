namespace EvMa.JobConsole.Monitoring;

public interface IProgressRegressionPolicy
{
    bool CanRegress(ProgressAddress address, ProgressValue previous, ProgressValue nextValue);
}
