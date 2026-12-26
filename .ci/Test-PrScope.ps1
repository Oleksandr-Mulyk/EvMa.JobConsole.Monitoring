#requires -Version 5.1
# Run only from accepted base code in the read-only checkout of pull_request_target.
# Never check out, build, import or execute the PR head in this job.
[CmdletBinding()]
param([string] $EventPath = $env:GITHUB_EVENT_PATH)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (Test-Path Variable:PSNativeCommandUseErrorActionPreference) {
    $PSNativeCommandUseErrorActionPreference = $false
}
. (Join-Path $PSScriptRoot 'ScopePolicy.ps1')
. (Join-Path $PSScriptRoot 'PendingTests.ps1')

function Invoke-Api {
    param([string[]] $Arguments, [switch] $NoOutput)
    $raw = @(& gh api --hostname github.com @Arguments)
    if ($LASTEXITCODE -ne 0) { throw 'GitHub API request failed.' }
    if (-not $NoOutput) { return (($raw -join "`n") | ConvertFrom-Json) }
}

$event = [System.IO.File]::ReadAllText($EventPath) | ConvertFrom-Json
$repo = $event.repository.full_name
$head = $event.pull_request.head.sha
$base = $event.pull_request.base.sha
$number = [int]$event.number
if ($repo -cnotmatch '^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$' -or
    $head -cnotmatch '^[a-f0-9]{40,64}$' -or $base -cnotmatch '^[a-f0-9]{40,64}$' -or $number -lt 1) {
    throw 'Invalid PR event identifiers.'
}

function Write-ScopeStatus {
    param([string] $State, [string] $Description)
    Invoke-Api @('--method', 'POST', "repos/$repo/statuses/$head", '-f', "state=$State",
        '-f', 'context=evma/scope', '-f', "description=$Description") -NoOutput
}

function Read-RegistryAtCommit {
    param([string] $Commit)
    $data = Invoke-Api @("repos/$repo/contents/.ci/pending-tests.json?ref=$Commit")
    if ($data.type -cne 'file' -or $data.encoding -cne 'base64' -or $data.size -gt 1048576) {
        throw 'Unexpected registry content response.'
    }
    $json = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($data.content))
    return ,(ConvertFrom-PendingRegistry $json)
}

Write-ScopeStatus 'pending' 'Checking approved task scope'
try {
    $pr = Invoke-Api @("repos/$repo/pulls/$number")
    if ($pr.head.sha -cne $head -or $pr.base.sha -cne $base -or
        $pr.head.repo.full_name -ine $repo -or $pr.base.repo.full_name -ine $repo -or
        $pr.base.ref -cne 'main' -or $pr.state -ne 'open') {
        throw 'PR event changed or is not a same-repository task targeting main.'
    }
    if ($pr.head.ref -cnotmatch '^task/([1-9][0-9]*)-[a-z0-9]+(-[a-z0-9]+)*$') {
        throw 'The PR branch must reference one GitHub Issue: task/<issue>-<slug>.'
    }
    $issueNumber = [int]$Matches[1]
    $issue = Invoke-Api @("repos/$repo/issues/$issueNumber")
    if ($issue.state -cne 'open' -or $null -ne $issue.PSObject.Properties['pull_request']) {
        throw 'Task must reference an open Issue, not a PR.'
    }

    $policy = [System.IO.File]::ReadAllText((Join-Path $PSScriptRoot 'owner.json')) | ConvertFrom-Json
    $owner = $policy.ownerLogin
    if ([string]::IsNullOrWhiteSpace($owner)) {
        $repository = Invoke-Api @("repos/$repo")
        if ($repository.owner.type -ne 'User') {
            throw 'Organization repositories require an explicitly configured ownerLogin in accepted .ci/owner.json.'
        }
        $owner = $repository.owner.login
    }
    if ($owner -cnotmatch '^[A-Za-z0-9][A-Za-z0-9-]{0,38}$' -or $issue.user.login -ine $owner) {
        throw 'Issue was not authored by the configured Product Owner.'
    }
    $scope = ConvertFrom-EvMaIssueScope $issue.body

    # List PR files with both sides of renames. GitHub caps this list at 3,000; fail closed at the cap.
    $count = [int]$pr.changed_files
    if ($count -lt 1 -or $count -gt 3000) { throw 'Unsupported number of PR files.' }
    $files = @()
    $pages = [int][Math]::Ceiling($count / 100.0)
    for ($page = 1; $page -le $pages; $page++) {
        $files += @(Invoke-Api @("repos/$repo/pulls/$number/files?per_page=100&page=$page"))
    }
    if ($files.Count -ne $count) { throw 'PR file list is incomplete or changed during validation.' }
    $paths = @()
    foreach ($file in $files) {
        $paths += $file.filename
        if ($file.status -eq 'renamed' -or $file.status -eq 'copied') {
            if ($null -eq $file.PSObject.Properties['previous_filename'] -or
                [string]::IsNullOrWhiteSpace($file.previous_filename)) { throw 'Missing old path for rename/copy.' }
            $paths += $file.previous_filename
        }
    }
    Assert-EvMaChangedPaths $scope $paths
    if ($paths -ccontains 'src/.evma-xml-documentation-pending.md') {
        $phase = @($files | Where-Object { $_.filename -ceq 'src/.evma-xml-documentation-pending.md' })
        if ($phase.Count -ne 1 -or
            ($scope.role -ceq 'documentation' -and $phase[0].status -cne 'removed') -or
            ($scope.role -ceq 'infrastructure' -and $phase[0].status -cne 'added')) {
            throw 'Invalid XML documentation phase transition.'
        }
    }
    $headCommit = Invoke-Api @("repos/$repo/git/commits/$head")
    $treeSha = $headCommit.tree.sha
    if ($treeSha -cnotmatch '^[a-f0-9]{40,64}$') { throw 'Invalid head tree identifier.' }
    $tree = Invoke-Api @("repos/$repo/git/trees/${treeSha}?recursive=1")
    if ($tree.truncated) { throw 'Cannot verify file modes: GitHub tree was truncated.' }
    $modes = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
    foreach ($item in $tree.tree) { $modes.Add($item.path, $item.mode) }
    foreach ($file in $files) {
        if ($file.status -eq 'removed') { continue }
        if (-not $modes.ContainsKey($file.filename)) { throw "File missing from head tree: $($file.filename)" }
        $mode = $modes[$file.filename]
        if ($mode -cne '100644' -and -not ($scope.role -eq 'infrastructure' -and $mode -ceq '160000')) {
            throw "Unsupported changed file mode: $($file.filename)"
        }
    }
    $approval = Get-EvMaSamplesFrameworkApproval $scope
    if ($null -ne $approval -and $paths -ccontains $approval.path) {
        function Read-SamplesApprovalText([string] $Path,[string] $Commit) {
            $data = Invoke-Api @("repos/$repo/contents/${Path}?ref=$Commit")
            if ($data.type -cne 'file' -or $data.encoding -cne 'base64' -or $data.size -gt 1048576) {
                throw 'Unexpected Samples approval content response.'
            }
            return [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($data.content))
        }
        $entry = @($files | Where-Object { $_.filename -ceq $approval.path })
        if ($entry.Count -ne 1 -or $entry[0].status -cne 'modified') {
            throw 'Approved Samples project must already exist and may only be modified.'
        }
        $manifest = (Read-SamplesApprovalText '.evma/manifest.json' $base) | ConvertFrom-Json
        $before = Read-SamplesApprovalText $approval.path $base
        $after = Read-SamplesApprovalText $approval.path $head
        Assert-EvMaSamplesFrameworkChange $scope $manifest.name $before $after
    }
    if ($paths -ccontains '.ci/pending-tests.json') {
        $before = Read-RegistryAtCommit $base
        $after = Read-RegistryAtCommit $head
        Assert-PendingRegistryChanges $before $after $scope.role $issueNumber
    }

    $latest = Invoke-Api @("repos/$repo/pulls/$number")
    $latestIssue = Invoke-Api @("repos/$repo/issues/$issueNumber")
    if ($latest.head.sha -cne $head -or $latest.base.sha -cne $base -or
        $latest.state -ne 'open' -or $latestIssue.state -ne 'open' -or
        $latestIssue.body -cne $issue.body -or $latestIssue.updated_at -cne $issue.updated_at) {
        throw 'PR or approved Issue changed during validation. Run the check again.'
    }
    Write-ScopeStatus 'success' 'Approved task paths verified'
    Write-Host "Approved Issue #$issueNumber; role $($scope.role). Scope verified."
}
catch {
    Write-Error -ErrorAction Continue $_.Exception.Message
    try { Write-ScopeStatus 'failure' 'Approved task scope check failed' }
    catch { Write-Error -ErrorAction Continue 'Unable to publish failure status; inspect the workflow run.' }
    throw
}
