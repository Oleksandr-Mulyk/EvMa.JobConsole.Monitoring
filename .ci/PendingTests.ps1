# Shared deterministic xUnit native XML registry validation. Functions only.

function Assert-ExactFields {
    param([object] $Object, [string[]] $Fields, [string] $Context)
    if ($null -eq $Object -or $Object -isnot [pscustomobject]) { throw "Expected JSON object: $Context" }
    $names = @($Object.PSObject.Properties.Name)
    if ($names.Count -ne $Fields.Count) { throw "Unexpected JSON fields: $Context" }
    foreach ($field in $Fields) {
        if ($names -cnotcontains $field) { throw "Missing or unexpected field '$field': $Context" }
    }
}

function ConvertFrom-PendingRegistry {
    param([string] $Json)
    $registry = $Json | ConvertFrom-Json
    Assert-ExactFields $registry @('schemaVersion', 'tests') 'pending registry'
    if ($registry.schemaVersion -ne 1 -or $registry.tests -isnot [array]) {
        throw 'Unsupported pending registry schema; tests must be an array.'
    }
    $entries = New-Object 'System.Collections.Generic.Dictionary[string,object]' ([StringComparer]::Ordinal)
    foreach ($entry in $registry.tests) {
        Assert-ExactFields $entry @('suite', 'testName', 'issue', 'exceptionType') 'registry entry'
        if ($entry.suite -cnotin @('UnitTests', 'IntegrationTests') -or
            $entry.testName -isnot [string] -or [string]::IsNullOrWhiteSpace($entry.testName) -or
            ($entry.issue -isnot [int] -and $entry.issue -isnot [long]) -or $entry.issue -lt 1 -or
            $entry.issue -gt [int]::MaxValue -or $entry.exceptionType -isnot [string] -or
            $entry.exceptionType -cnotmatch '^[A-Za-z_][A-Za-z0-9_.+`]*$') {
            throw 'Invalid pending registry entry.'
        }
        $key = "$($entry.suite):$($entry.testName)"
        if ($entries.ContainsKey($key)) { throw "Duplicate pending test: $key" }
        $entries.Add($key, $entry)
    }
    # Keep the dictionary as a single object even when it is empty.
    return ,$entries
}

function Read-PendingRegistry {
    param([string] $Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Pending registry missing: $Path" }
    return ,(ConvertFrom-PendingRegistry ([System.IO.File]::ReadAllText($Path)))
}

function Assert-PendingRegistryChanges {
    param([object] $Before, [object] $After, [string] $Role, [int] $Issue)
    # Tester adds entries, never edits/removes existing entries. Owner infrastructure
    # tasks can alter the registry explicitly after accepting implementation.
    if ($Role -eq 'infrastructure') { return }
    foreach ($key in $Before.Keys) {
        if (-not $After.ContainsKey($key)) {
            throw "Unauthorized pending entry removal: $key"
        }
        $old = $Before[$key]
        $new = $After[$key]
        if ($old.issue -ne $new.issue -or $old.exceptionType -cne $new.exceptionType) {
            throw "Unauthorized pending entry edit: $key"
        }
    }
    foreach ($key in $After.Keys) {
        if (-not $Before.ContainsKey($key) -and $Role -ne 'tester') {
            throw "Only an approved testing task may add pending entries: $key"
        }
    }
}

function Read-XunitXml {
    param([string] $Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw "Missing native xUnit XML: $Path" }
    $settings = New-Object System.Xml.XmlReaderSettings
    $settings.DtdProcessing = [System.Xml.DtdProcessing]::Prohibit
    $settings.XmlResolver = $null
    $reader = [System.Xml.XmlReader]::Create($Path, $settings)
    try {
        $doc = New-Object System.Xml.XmlDocument
        $doc.XmlResolver = $null
        $doc.Load($reader)
        return ,$doc
    }
    finally { $reader.Dispose() }
}

function Get-XmlCount {
    param([System.Xml.XmlElement] $Element, [string] $Attribute)
    $raw = $Element.GetAttribute($Attribute)
    $number = 0
    if ($raw -cnotmatch '^[0-9]+$' -or -not [int]::TryParse($raw, [ref]$number)) {
        throw "Invalid xUnit XML count: $Attribute"
    }
    return $number
}

function Test-XunitResult {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)] [string] $Path,
        [Parameter(Mandatory = $true)] [ValidateSet('UnitTests', 'IntegrationTests')] [string] $Suite,
        [Parameter(Mandatory = $true)] [string] $AssemblyName,
        [Parameter(Mandatory = $true)] [int] $RunnerExitCode,
        [Parameter(Mandatory = $true)] [object] $Registry,
        [int] $RequireIssue = 0,
        [switch] $Release
    )
    if ($RunnerExitCode -notin @(0, 1)) { throw "Unexpected xUnit runner exit code: $RunnerExitCode" }
    if ($Release -and $Registry.Count -ne 0) { throw 'Release requires an empty pending registry.' }
    $doc = Read-XunitXml $Path
    if ($doc.DocumentElement.Name -cne 'assemblies' -or
        $doc.DocumentElement.GetAttribute('schema-version') -cne '3') {
        throw 'Expected native xUnit XML schema 3.'
    }
    $assemblies = @($doc.SelectNodes('/assemblies/assembly'))
    if ($assemblies.Count -ne 1) { throw 'Expected exactly one test assembly in the XML.' }
    $assembly = $assemblies[0]
    $name = $assembly.GetAttribute('name').Replace('\', '/').Split('/')[-1]
    if ($name -cne "$AssemblyName.dll" -and $name -cne "$AssemblyName.exe" -and $name -cne $AssemblyName) {
        throw "Unexpected test assembly: $name"
    }
    $counts = @{}
    foreach ($attribute in @('total', 'passed', 'failed', 'skipped', 'not-run', 'errors')) {
        $counts[$attribute] = Get-XmlCount $assembly $attribute
    }
    if ($counts.errors -ne 0 -or @($assembly.SelectNodes('./errors/error')).Count -ne 0) {
        throw 'xUnit assembly/runner errors detected.'
    }
    $nodes = @($assembly.SelectNodes('./collection/test'))
    if ($nodes.Count -eq 0) { throw "No tests discovered in $AssemblyName despite a nonempty test project." }
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
    $actual = @{ Pass = 0; Fail = 0; Skip = 0; NotRun = 0 }
    $unexpected = @()
    foreach ($test in $nodes) {
        $testName = $test.GetAttribute('name')
        $key = "${Suite}:$testName"
        if ([string]::IsNullOrWhiteSpace($testName) -or -not $seen.Add($key)) {
            throw "Ambiguous or missing xUnit display name: $key"
        }
        $result = $test.GetAttribute('result')
        if ($result -cnotin @('Pass', 'Fail', 'Skip', 'NotRun')) { throw "Unknown result: $result" }
        $actual[$result]++
        $pending = $Registry.ContainsKey($key)
        if ($result -eq 'Pass') {
            if (@($test.SelectNodes('./failure')).Count -ne 0) { throw "Malformed passing result: $key" }
            if ($pending) { Write-Host "Pending test passed; Owner can remove its registry entry: $key" }
            continue
        }
        if ($result -in @('Skip', 'NotRun')) {
            $unexpected += "Skipped or not executed: $key"
            continue
        }
        $failure = @($test.SelectNodes('./failure'))
        if ($failure.Count -ne 1) { throw "Invalid failure record: $key" }
        $exception = $failure[0].GetAttribute('exception-type')
        if (-not $pending) {
            $unexpected += "Unregistered failure: $key ($exception)"
        }
        elseif ($Registry[$key].exceptionType -cne $exception) {
            $unexpected += "Unexpected exception: $key ($exception)"
        }
        elseif ($RequireIssue -gt 0 -and $Registry[$key].issue -eq $RequireIssue) {
            $unexpected += "Test for the current implementation issue must pass: $key"
        }
        else { Write-Host "Allowed pending failure: $key ($exception)" }
    }
    foreach ($key in $Registry.Keys) {
        if ($Registry[$key].suite -ceq $Suite -and -not $seen.Contains($key)) {
            $unexpected += "Registered test missing from runner results: $key"
        }
    }
    if ($counts.total -ne $nodes.Count -or $counts.passed -ne $actual.Pass -or
        $counts.failed -ne $actual.Fail -or $counts.skipped -ne $actual.Skip -or
        $counts['not-run'] -ne $actual.NotRun -or
        (($RunnerExitCode -eq 0) -ne ($actual.Fail -eq 0))) {
        throw 'Native xUnit XML counts or runner exit code disagree.'
    }
    if ($unexpected.Count -gt 0) { throw ($unexpected -join "`n") }
    Write-Host "Test gate passed: $AssemblyName"
}
