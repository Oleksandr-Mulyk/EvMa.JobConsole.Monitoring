#requires -Version 5.1
[CmdletBinding()]
param([int] $RequireIssue = 0, [switch] $Release, [switch] $NoRestore,
    [string] $LibraryRoot = (Split-Path -LiteralPath $PSScriptRoot),
    [string] $PolicyScript = (Join-Path $PSScriptRoot 'PendingTests.ps1'))

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Capture runner exit codes without PS7's native-command error translation.
if (Test-Path Variable:PSNativeCommandUseErrorActionPreference) {
    $PSNativeCommandUseErrorActionPreference = $false
}
. $PolicyScript

$root = [System.IO.Path]::GetFullPath($LibraryRoot)
$manifest = [System.IO.File]::ReadAllText((Join-Path $root '.evma/manifest.json')) | ConvertFrom-Json
if ($manifest.kind -eq 'workspace' -or $manifest.kind -cnotmatch '^[a-z][a-z0-9-]*$' -or $manifest.name -cnotmatch '^[A-Za-z][A-Za-z0-9]*(\.[A-Za-z][A-Za-z0-9]*)*$') {
    throw 'Invalid independent project manifest.'
}
$name = $manifest.name
$profile = 'library'
if ($null -ne $manifest.PSObject.Properties['profile']) { $profile = $manifest.profile }
elseif ($manifest.kind -ne 'library') { throw 'Missing project profile.' }
if ($profile -cnotin @('library', 'application')) { throw 'Invalid project profile.' }
$registry = Read-PendingRegistry (Join-Path $root '.ci/pending-tests.json')
if ($Release -and $registry.Count -gt 0) { throw 'Release requires an empty pending registry.' }
if ($RequireIssue -lt 0) { throw 'Invalid implementation Issue number.' }

function Invoke-DotnetCheck {
    param([string[]] $Arguments)
    & dotnet @Arguments | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "dotnet failed: $Arguments" }
}

# Enumerate only authored source; never count SDK-generated files or reparse-point directories.
function Get-AuthoredCSharp {
    param([string] $Directory)
    foreach ($item in Get-ChildItem -LiteralPath $Directory -Force) {
        if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw "Unexpected reparse point: $($item.FullName)"
        }
        if ($item.PSIsContainer) {
            if ($item.Name -notin @('bin', 'obj', 'artifacts', '.git')) {
                Get-AuthoredCSharp $item.FullName
            }
        }
        elseif ($item.Extension -ieq '.cs') { $item }
    }
}

Push-Location -LiteralPath $root
try {
    if (-not $NoRestore) { Invoke-DotnetCheck @('restore', "$name.slnx") }
    Invoke-DotnetCheck @('build', "$name.slnx", '--no-restore', '-c', 'Release')
    Invoke-DotnetCheck @('format', "$name.slnx", '--no-restore', '--verify-no-changes')
    $folders = @('src', 'tests')
    if ($profile -eq 'library') { $folders += 'samples' }
    foreach ($folder in $folders) {
        foreach ($file in Get-AuthoredCSharp (Join-Path $root $folder)) {
            $lineNumber = 0
            foreach ($line in [System.IO.File]::ReadLines($file.FullName)) {
                $lineNumber++
                if ($line.Length -gt 120) {
                    throw "C# line exceeds 120 characters: $($file.FullName):$lineNumber"
                }
            }
        }
    }
    $results = Join-Path (Join-Path $root 'artifacts') ("tests-" + [guid]::NewGuid().ToString('N').Substring(0, 8))
    [void][System.IO.Directory]::CreateDirectory($results)
    foreach ($suite in @('UnitTests', 'IntegrationTests')) {
        $assembly = "$name.$suite"
        $directory = Join-Path $root "tests/$assembly"
        $project = Join-Path $directory "$assembly.csproj"
        if (-not (Test-Path -LiteralPath $project -PathType Leaf)) { throw "Missing test project: $project" }
        $authored = @(Get-AuthoredCSharp $directory)
        if ($authored.Count -eq 0) {
            if ($Release -or @($registry.Values | Where-Object { $_.suite -ceq $suite }).Count -gt 0) {
                throw "Empty test suite not allowed: $suite"
            }
            Write-Host "No authored tests in scaffolded $suite yet; no tests marked as passed."
            continue
        }
        $xml = Join-Path $results "$suite.xml"
        & dotnet run --no-build --no-restore --project $project -c Release -- -result-xml $xml | Out-Host
        $runnerExit = $LASTEXITCODE
        Test-XunitResult -Path $xml -Suite $suite -AssemblyName $assembly -RunnerExitCode $runnerExit `
            -Registry $registry -RequireIssue $RequireIssue -Release:$Release
    }
    if ($Release -and $profile -eq 'library') {
        Invoke-DotnetCheck @('run', '--no-build', '--no-restore', '--project',
            "samples/$name.Samples/$name.Samples.csproj", '-c', 'Release')
        Invoke-DotnetCheck @('pack', "src/$name/$name.csproj", '--no-build', '--no-restore', '-c', 'Release',
            '-o', 'artifacts/packages')
        Write-Host 'Package created locally. No publication or release performed.'
    }
    elseif ($Release) {
        Invoke-DotnetCheck @('publish', "src/$name/$name.csproj", '--no-build', '--no-restore', '-c', 'Release',
            '-o', 'artifacts/publish')
        Write-Host 'Application output created locally. No remote publication performed.'
    }
    Write-Host 'Project checks passed.'
}
finally { Pop-Location }
