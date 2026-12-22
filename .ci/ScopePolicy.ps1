# Shared deterministic path and task-scope policy. Functions only.
# Do not execute data taken from Issues, file paths, or PR metadata.

function Get-EvMaTaskRole {
    param([string] $Type)
    switch -CaseSensitive ($Type) {
        'architecture' { return 'scaffolding' }
        'scaffolding' { return 'scaffolding' }
        'samples' { return 'samples' }
        'documentation' { return 'documentation' }
        'testing' { return 'tester' }
        'implementation' { return 'developer' }
        'bug' { return 'developer' }
        'refactoring' { return 'developer' }
        'infrastructure' { return 'infrastructure' }
        default { throw "Unsupported task type: $Type" }
    }
}

function Assert-EvMaRelativePath {
    param([string] $Path, [switch] $AllowDirectory)
    # English, repository-relative paths only; no wildcard, escape, traversal, special or quoted paths.
    if ([string]::IsNullOrWhiteSpace($Path) -or $Path.Length -gt 400 -or
        $Path -cnotmatch '^[A-Za-z0-9._-][A-Za-z0-9._/ -]*$' -or
        $Path.Contains('//') -or $Path -match '(^|/)(\.|\.\.|\.git)(/|$)' -or
        $Path -match '(^|/)[^/]*[. ](/|$)' -or
        (-not $AllowDirectory -and $Path.EndsWith('/'))) {
        throw "Unsafe repository-relative path: $Path"
    }
}

function Assert-EvMaRolePath {
    param([string] $Path, [string] $Role)
    Assert-EvMaRelativePath $Path
    $allowed = $false
    switch -CaseSensitive ($Role) {
        'developer' {
            $allowed = $Path -cmatch '^src/.+\.cs$'
        }
        'tester' {
            $allowed = $Path -cmatch '^tests/.+\.cs$' -or $Path -ceq '.ci/pending-tests.json'
        }
        'scaffolding' {
            $allowed = $Path -cmatch '^src/.+\.(cs|txt)$' -or $Path -cmatch '^docs/.+\.md$'
        }
        'samples' { $allowed = $Path -cmatch '^samples/.+\.(cs|md)$' }
        'documentation' {
            $allowed = $Path -ceq 'README.md' -or $Path -cmatch '^docs/.+\.md$' -or $Path -cmatch '^src/.+\.cs$'
        }
        'infrastructure' { $allowed = $true }
        default { throw "Invalid task role: $Role" }
    }
    # AGENTS instructions and policy must not be redefined inside a source/test subtree.
    if ($Role -cne 'infrastructure' -and
        ($Path -match '(^|/)(AGENTS\.md|\.codex|\.github|\.ci|\.evma)(/|$)') -and
        $Path -cne '.ci/pending-tests.json') { $allowed = $false }
    if ($Path -match '(^|/)(bin|obj|artifacts|\.git)(/|$)') { $allowed = $false }
    if (-not $allowed) { throw "Role '$Role' cannot change '$Path'." }
}

function New-EvMaIssueScope {
    param([string] $Type, [string[]] $Paths)
    $role = Get-EvMaTaskRole $Type
    if ($Paths.Count -eq 0) { throw 'Specify -AllowedPath with exact files or directory prefixes ending in /.' }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
    foreach ($path in $Paths) {
        Assert-EvMaRelativePath $path -AllowDirectory
        if (-not $seen.Add($path)) { throw "Duplicate scope path: $path" }
        if ($path.EndsWith('/')) {
            if ($role -eq 'infrastructure') {
                throw 'Infrastructure tasks require exact file paths, not entire directories.'
            }
            # The final file-level check always enforces the role boundary.
            if ($role -eq 'developer' -and -not $path.StartsWith('src/', [StringComparison]::Ordinal)) {
                throw "Developer directory scope must be under src/: $path"
            }
            if ($role -eq 'tester' -and -not $path.StartsWith('tests/', [StringComparison]::Ordinal)) {
                throw "Tester directory scope must be under tests/: $path"
            }
            if ($role -eq 'samples' -and -not $path.StartsWith('samples/', [StringComparison]::Ordinal)) {
                throw "Samples directory scope must be under samples/: $path"
            }
            if ($role -in @('scaffolding', 'documentation') -and
                -not ($path.StartsWith('src/', [StringComparison]::Ordinal) -or
                      $path.StartsWith('docs/', [StringComparison]::Ordinal))) {
                throw "Directory scope is outside source/documentation: $path"
            }
        }
        else { Assert-EvMaRolePath $path $role }
    }
    return [pscustomobject]@{ schemaVersion = 1; type = $Type; role = $role; paths = @($Paths) }
}

function ConvertFrom-EvMaIssueScope {
    param([string] $Body)
    $found = [regex]::Matches($Body, '(?s)<!-- evma-scope\s*(\{.*?\})\s*-->')
    if ($found.Count -ne 1) { throw 'Expected exactly one Owner-approved EvMa scope block in the Issue.' }
    $scope = $found[0].Groups[1].Value | ConvertFrom-Json
    $fields = @($scope.PSObject.Properties.Name)
    if ($fields.Count -ne 4 -or @('schemaVersion', 'type', 'role', 'paths' |
        Where-Object { $fields -cnotcontains $_ }).Count -ne 0 -or
        $scope.schemaVersion -ne 1 -or $scope.paths -isnot [array]) {
        throw 'Invalid EvMa Issue scope schema.'
    }
    foreach ($path in $scope.paths) {
        if ($path -isnot [string]) { throw 'Scope paths must be strings.' }
    }
    $validated = New-EvMaIssueScope $scope.type @($scope.paths)
    if ($validated.role -cne $scope.role) { throw 'Task role disagrees with Issue type.' }
    return $validated
}

function Assert-EvMaChangedPaths {
    param([object] $Scope, [string[]] $Paths)
    if ($Paths.Count -eq 0) { throw 'Task contains no changed paths.' }
    foreach ($path in $Paths) {
        Assert-EvMaRolePath $path $Scope.role
        $matched = $false
        foreach ($allowed in $Scope.paths) {
            if ($allowed.EndsWith('/')) {
                if ($path.StartsWith($allowed, [StringComparison]::Ordinal)) { $matched = $true; break }
            }
            elseif ($path -ceq $allowed) { $matched = $true; break }
        }
        if (-not $matched) { throw "Path not approved by the Issue: $path" }
    }
}
