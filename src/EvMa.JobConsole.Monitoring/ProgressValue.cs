namespace EvMa.JobConsole.Monitoring;

public sealed record ProgressValue
{
    public ProgressValue(double? completed, double? total, string? unit = null) => throw new NotImplementedException();
    public static ProgressValue Determinate(double completed, double total,
        string? unit = null) => throw new NotImplementedException();
    public static ProgressValue Indeterminate(string? unit = null) => throw new NotImplementedException();
    public ProgressKind Kind => throw new NotImplementedException();
    public double? Completed => throw new NotImplementedException();
    public double? Total => throw new NotImplementedException();
    public string? Unit => throw new NotImplementedException();
    public double? Fraction => throw new NotImplementedException();
}
