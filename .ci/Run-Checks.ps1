#requires -Version 5.1
[CmdletBinding(SupportsShouldProcess = $true)]
param([int] $RequireIssue = 0, [switch] $Release, [switch] $NoRestore,
    [ValidateSet('none', 'scaffolding', 'developer', 'tester', 'samples', 'documentation', 'infrastructure')]
    [string] $TaskRole = 'none', [switch] $Offline,
    [string] $LibraryRoot = (Split-Path -LiteralPath $PSScriptRoot),
    [string] $PolicyScript = (Join-Path $PSScriptRoot 'PendingTests.ps1'))

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Capture runner exit codes without PS7's native-command error translation.
if (Test-Path Variable:PSNativeCommandUseErrorActionPreference) {
    $PSNativeCommandUseErrorActionPreference = $false
}
. $PolicyScript
. (Join-Path ([System.IO.Path]::GetDirectoryName($PolicyScript)) 'ScopePolicy.ps1')

$root = [System.IO.Path]::GetFullPath($LibraryRoot).TrimEnd([char[]]@('\', '/'))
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
if ($TaskRole -ne 'none' -and $RequireIssue -lt 1) { throw 'A task role requires a positive Issue number.' }
if ($Release -and $Offline) { throw 'Release requires online restore and NuGet audit.' }

# Validate the actual managed bytes against the recorded baseline. No normalization, rewrite or bypass.
# The installed wrapper is the trusted executable; the manifest must not be changed by a task agent.
& git --no-optional-locks -C $root cat-file -e 'HEAD:.evma/manifest.json'
if ($LASTEXITCODE -ne 0) { throw 'Managed configuration manifest is not tracked at HEAD.' }
& git --no-optional-locks -C $root -c core.fsmonitor=false diff --quiet HEAD -- .evma/manifest.json
if ($LASTEXITCODE -ne 0) { throw 'Managed configuration manifest differs from HEAD or cannot be verified.' }
$seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($record in $manifest.managedFiles) {
    Assert-EvMaRelativePath $record.path
    if (-not $seen.Add($record.path) -or $record.sha256 -cnotmatch '^[a-f0-9]{64}$') {
        throw 'Invalid managed configuration manifest record.'
    }
    $file = [IO.Path]::GetFullPath((Join-Path $root $record.path))
    $cursor = $file
    while ($cursor -ine $root) {
        if (-not (Test-Path -LiteralPath $cursor)) { throw "Missing managed configuration: $cursor" }
        if (((Get-Item -LiteralPath $cursor -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw "Reparse point in managed configuration: $cursor"
        }
        $cursor = [IO.Path]::GetDirectoryName($cursor)
    }
    $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -cne $record.sha256) {
        throw "Configuration hash mismatch: $($record.path); expected $($record.sha256); actual $actual"
    }
}
if ($seen.Count -eq 0) { throw 'Empty managed configuration manifest.' }

# A tracked, explicit pre-documentation marker is initialized only for new libraries.
# Its absence is strict (including legacy libraries); documentation acceptance removes it.
$pendingPath = Join-Path $root 'src/.evma-xml-documentation-pending.md'
$pending = Test-Path -LiteralPath $pendingPath
if ($pending) {
    $item = Get-Item -LiteralPath $pendingPath -Force
    if ($profile -cne 'library' -or $item.PSIsContainer -or
        ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or
        [IO.File]::ReadAllText($pendingPath).Trim() -cne 'XML documentation pending') {
        throw 'Invalid XML documentation phase marker.'
    }
}
$deferXml = -not $Release -and (
    ($profile -ceq 'library' -and $pending -and $TaskRole -cin @('none','scaffolding','samples','infrastructure')) -or
    ($profile -ceq 'application' -and $TaskRole -ceq 'scaffolding'))
$formatArgs = @('format', "$name.slnx", '--no-restore', '--verify-no-changes')
if ($deferXml) {
    $formatArgs += @('--exclude-diagnostics', 'CS1591')
}
Write-Host "Canonical checks: Issue #$RequireIssue; role $TaskRole; offline $Offline; release $Release"
Write-Host "Formatter: dotnet $($formatArgs -join ' ')"
if (-not $PSCmdlet.ShouldProcess($root, 'Restore, build, format and execute native test gates')) { return }


function Invoke-DotnetCheck {
    param([string[]] $Arguments)
    & dotnet @Arguments | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "dotnet failed: $Arguments (exit code $LASTEXITCODE)" }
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

$artifactRoot = Join-Path $root 'artifacts'
$previous = @{}
$settings = @{
    ArtifactsPath = (Join-Path $artifactRoot 'checks')
    UseArtifactsOutput = 'true'
}
if ($Offline) {
    $packages = $env:NUGET_PACKAGES
    if ([string]::IsNullOrWhiteSpace($packages)) { $packages = Join-Path $HOME '.nuget/packages' }
    if (-not (Test-Path -LiteralPath $packages -PathType Container)) { throw 'Local NuGet package cache is missing.' }
    $settings.NUGET_PACKAGES = $packages
    $settings.DOTNET_CLI_HOME = (Join-Path $artifactRoot 'dotnet-home')
    $settings.NUGET_HTTP_CACHE_PATH = (Join-Path $artifactRoot 'nuget-http')
    $settings.NUGET_PLUGINS_CACHE_PATH = (Join-Path $artifactRoot 'nuget-plugins')
    $settings.DOTNET_CLI_TELEMETRY_OPTOUT = '1'
    $settings.DOTNET_CLI_WORKLOAD_UPDATE_NOTIFY_DISABLE = 'true'
    $settings.MSBUILDDISABLENODEREUSE = '1'
    $settings.DOTNET_CLI_USE_MSBUILD_SERVER = '0'
}
Push-Location -LiteralPath $root
try {
    foreach ($key in $settings.Keys) {
        $previous[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
        [Environment]::SetEnvironmentVariable($key, $settings[$key], 'Process')
    }
    if (-not $NoRestore) {
        $restoreArgs = @('restore', "$name.slnx")
        if ($Offline) { $restoreArgs += @('--source', $packages) }
        Invoke-DotnetCheck $restoreArgs
    }
    $buildArgs = @('build', "$name.slnx", '--no-restore', '-c', 'Release')
    if ($profile -ceq 'library' -and -not $deferXml) {
        $buildArgs += '-warnaserror:CS1591'
    }
    Invoke-DotnetCheck $buildArgs
    Invoke-DotnetCheck $formatArgs
    if ($TaskRole -ceq 'documentation' -and $pending) {
        throw 'Final XML documentation task must remove src/.evma-xml-documentation-pending.md in its approved scope.'
    }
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
finally {
    foreach ($key in $previous.Keys) {
        [Environment]::SetEnvironmentVariable($key, $previous[$key], 'Process')
    }
    Pop-Location
}
