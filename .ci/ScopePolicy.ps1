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
    param([string] $Path, [string] $Role, [string] $ApprovedSamplesProject)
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
        'samples' {
            $allowed = $Path -cmatch '^samples/.+\.(cs|md)$' -or
                (-not [string]::IsNullOrWhiteSpace($ApprovedSamplesProject) -and $Path -ceq $ApprovedSamplesProject -and
                    $Path -cmatch '^samples/([A-Za-z][A-Za-z0-9.]*\.Samples)/\1\.csproj$')
        }
        'documentation' {
            $allowed = $Path -ceq 'README.md' -or $Path -cmatch '^docs/.+\.md$' -or $Path -cmatch '^src/.+\.cs$'
        }
        'infrastructure' { $allowed = $true }
        default { throw "Invalid task role: $Role" }
    }
    # The stage may be completed only in an explicitly scoped documentation task.
    # Infrastructure may initialize it only through exact Owner-approved scope.
    if ($Path -ceq 'src/.evma-xml-documentation-pending.md') {
        $allowed = $Role -cin @('documentation','infrastructure')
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
    # An additive Owner clarification grants one explicit dependency, not arbitrary MSBuild edits.
    $markers = [regex]::Matches($Body, '(?i)<!--\s*evma-samples-framework\b')
    if ($markers.Count -gt 0) {
        $approved = [regex]::Matches($Body,
            '(?m)^<!-- evma-samples-framework: (samples/[^\s]+\.csproj) ([A-Za-z][A-Za-z0-9.]*) -->\r?$')
        if ($markers.Count -ne 1 -or $approved.Count -ne 1 -or $validated.role -cne 'samples') {
            throw 'Invalid or duplicate Owner Samples FrameworkReference approval.'
        }
        $project = $approved[0].Groups[1].Value
        $reference = $approved[0].Groups[2].Value
        Assert-EvMaRolePath $project 'samples' $project
        # The exact approval does not expand the previously approved package path prefixes.
        $inside = $false
        foreach ($allowed in $validated.paths) {
            if ($allowed.EndsWith('/') -and $project.StartsWith($allowed,[StringComparison]::Ordinal)) { $inside = $true }
        }
        if (-not $inside) { throw 'Samples project approval lies outside the original approved scope.' }
        $validated | Add-Member -NotePropertyName samplesFramework -NotePropertyValue (
            [pscustomobject]@{path=$project;reference=$reference})
    }
    return $validated
}

function Get-EvMaSamplesFrameworkApproval {
    param([object] $Scope)
    if ($Scope.role -ceq 'samples' -and $null -ne $Scope.PSObject.Properties['samplesFramework']) {
        return $Scope.samplesFramework
    }
}

function Read-EvMaProjectXml {
    param([string] $Text)
    if ([string]::IsNullOrWhiteSpace($Text) -or $Text.Length -gt 1048576) { throw 'Invalid Samples project XML size.' }
    $settings = New-Object System.Xml.XmlReaderSettings
    $settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
    $settings.XmlResolver = $null
    $reader = [System.Xml.XmlReader]::Create(([IO.StringReader]::new($Text)),$settings)
    try {
        $document = New-Object System.Xml.XmlDocument
        $document.XmlResolver = $null
        $document.PreserveWhitespace = $true
        $document.Load($reader)
        if ($document.PSBase.DocumentElement.PSBase.Name -cne 'Project' -or $document.PSBase.DocumentElement.PSBase.NamespaceURI -cne '') {
            throw 'Expected an ordinary SDK-style MSBuild project.'
        }
        # Ignore indentation only at Project/ItemGroup level. Preserve property values, attributes,
        # comments, conditions, imports and all other XML exactly.
        foreach ($parent in @($document.PSBase.DocumentElement) + @($document.PSBase.SelectNodes('/Project/ItemGroup'))) {
            foreach ($node in @($parent.PSBase.ChildNodes)) {
                if ($node.PSBase.NodeType -eq [System.Xml.XmlNodeType]::Whitespace) { [void]$parent.PSBase.RemoveChild($node) }
            }
        }
        return ,$document
    }
    finally { $reader.Dispose() }
}

function Assert-EvMaSamplesFrameworkChange {
    param([object] $Scope,[string] $LibraryName,[string] $Before,[string] $After)
    $approval = Get-EvMaSamplesFrameworkApproval $Scope
    if ($null -eq $approval -or $LibraryName -cnotmatch '^[A-Za-z][A-Za-z0-9]*(\.[A-Za-z][A-Za-z0-9]*)*$' -or
        $approval.path -cne "samples/$LibraryName.Samples/$LibraryName.Samples.csproj") {
        throw 'Samples dependency approval must target the library own Samples project.'
    }
    $old = Read-EvMaProjectXml $Before
    $new = Read-EvMaProjectXml $After
    $oldMatches = @($old.PSBase.SelectNodes('/Project/ItemGroup/FrameworkReference') | Where-Object {
        $_.PSBase.GetAttribute('Include') -ceq $approval.reference
    })
    $newMatches = @($new.PSBase.SelectNodes('/Project/ItemGroup/FrameworkReference') | Where-Object {
        $_.PSBase.GetAttribute('Include') -ceq $approval.reference
    })
    if ($oldMatches.Count -ne 0 -or $newMatches.Count -ne 1) {
        throw 'Expected exactly one newly added approved FrameworkReference.'
    }
    $added = $newMatches[0]
    $group = $added.PSBase.ParentNode
    if ($added.PSBase.Attributes.Count -ne 1 -or $added.PSBase.ChildNodes.Count -ne 0 -or $group.PSBase.Attributes.Count -ne 0) {
        throw 'Approved FrameworkReference must be a plain unconditional Include without metadata.'
    }
    [void]$group.PSBase.RemoveChild($added)
    if ($old.PSBase.OuterXml -ceq $new.PSBase.OuterXml) { return }
    # The reference may be in a new unconditional ItemGroup, but it may contain nothing else.
    if ($group.PSBase.ChildNodes.Count -eq 0) {
        [void]$group.PSBase.ParentNode.PSBase.RemoveChild($group)
        if ($old.PSBase.OuterXml -ceq $new.PSBase.OuterXml) { return }
    }
    throw 'Samples project contains changes other than the approved FrameworkReference.'
}

function Assert-EvMaChangedPaths {
    param([object] $Scope, [string[]] $Paths)
    if ($Paths.Count -eq 0) { throw 'Task contains no changed paths.' }
    $approval = Get-EvMaSamplesFrameworkApproval $Scope
    $project = if ($null -ne $approval) { $approval.path } else { '' }
    foreach ($path in $Paths) {
        Assert-EvMaRolePath $path $Scope.role $project
        if ($path -ceq 'src/.evma-xml-documentation-pending.md' -and
            $Scope.paths -cnotcontains $path) { throw 'XML documentation phase requires an exact approved path.' }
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
