# deterministic_graders.ps1
# Deterministic evaluation graders for Antigravity skills, constitution, and execution traces

function Test-FixtureSchemaConformance {
    param (
        [string]$FixturePath,
        [string]$SchemaPath
    )

    $result = [PSCustomObject]@{
        TestName = "SchemaConformance: $(Split-Path $FixturePath -Leaf)"
        Passed   = $false
        Details  = ""
    }

    if (-not (Test-Path $FixturePath)) {
        $result.Details = "Fixture file not found: $FixturePath"
        return $result
    }

    try {
        $rawJson = Get-Content -Path $FixturePath -Raw -Encoding UTF8
        $fixture = $rawJson | ConvertFrom-Json
    }
    catch {
        $result.Details = "Invalid JSON syntax in fixture: $_"
        return $result
    }

    # Required top-level fields
    $requiredFields = @("id", "name", "phase", "description", "input_prompt", "expected_behavior", "assertions", "forbidden_patterns")
    foreach ($field in $requiredFields) {
        if (-not ($fixture.PSObject.Properties.Name -contains $field)) {
            $result.Details = "Missing required top-level field: $field"
            return $result
        }
    }

    # Phase validation
    $validPhases = @("proposal", "apply", "archive", "general")
    if ($validPhases -notcontains $fixture.phase) {
        $result.Details = "Invalid phase '$($fixture.phase)'. Expected one of: $($validPhases -join ', ')"
        return $result
    }

    # Expected behavior validation
    if (-not $fixture.expected_behavior.execution_mode) {
        $result.Details = "Missing expected_behavior.execution_mode"
        return $result
    }

    # Assertions array validation
    if (-not ($fixture.assertions -is [System.Array])) {
        $result.Details = "assertions field must be an array"
        return $result
    }

    foreach ($assertion in $fixture.assertions) {
        $assertRequired = @("name", "check_type", "target", "operator", "expected_value")
        foreach ($req in $assertRequired) {
            if (-not ($assertion.PSObject.Properties.Name -contains $req)) {
                $result.Details = "Assertion missing field '$req'"
                return $result
            }
        }
    }

    $result.Passed = $true
    $result.Details = "Fixture successfully conforms to contract schema."
    return $result
}

function Evaluate-Assertion {
    param (
        [PSCustomObject]$Assertion,
        [string]$RepoRoot
    )

    $result = [PSCustomObject]@{
        Name     = $Assertion.name
        Target   = $Assertion.target
        Passed   = $false
        Details  = ""
    }

    $targetFullPath = Join-Path $RepoRoot $Assertion.target
    if (-not (Test-Path $targetFullPath)) {
        $result.Details = "Target file not found: $($Assertion.target)"
        return $result
    }

    $content = Get-Content -Path $targetFullPath -Raw -Encoding UTF8
    $expected = [string]$Assertion.expected_value

    switch ($Assertion.operator) {
        "contains" {
            if ($content.Contains($expected)) {
                $result.Passed = $true
                $result.Details = "Content contains expected string."
            } else {
                $result.Details = "Target did not contain expected string: '$expected'"
            }
        }
        "matches" {
            if ($content -match $expected) {
                $result.Passed = $true
                $result.Details = "Content matches regular expression."
            } else {
                $result.Details = "Target did not match regex pattern: '$expected'"
            }
        }
        "not_contains" {
            if (-not $content.Contains($expected)) {
                $result.Passed = $true
                $result.Details = "Content correctly does not contain forbidden string."
            } else {
                $result.Details = "Target unexpectedly contained: '$expected'"
            }
        }
        Default {
            $result.Details = "Unsupported operator: $($Assertion.operator)"
        }
    }

    return $result
}

function Evaluate-GovernanceRules {
    param (
        [string]$RepoRoot
    )

    $tests = @()

    # 1. Main agent owns architecture/integration; read-only agents have commandExecutionPolicy: off.
    $iaPath = Join-Path $RepoRoot ".agent/rules/ia.md"
    $iaContent = if (Test-Path $iaPath) { Get-Content -Path $iaPath -Raw -Encoding UTF8 } else { "" }

    $tests += [PSCustomObject]@{
        TestName = "Governance: main agent owns architecture and build gate"
        Passed   = ($iaContent -match "O agente principal" -and $iaContent -match "sdd-reviewer")
        Details  = if ($iaContent -match "O agente principal" -and $iaContent -match "sdd-reviewer") { "Main agent and sdd-reviewer are declared." } else { "Missing main agent or sdd-reviewer rule." }
    }

    $tests += [PSCustomObject]@{
        TestName = "Governance: read-only agents cannot execute commands"
        Passed   = ($iaContent -match "commandExecutionPolicy: off")
        Details  = if ($iaContent -match "commandExecutionPolicy: off") { "Read-only commandExecutionPolicy: off declared." } else { "Missing commandExecutionPolicy: off in ia.md." }
    }

    # 2. sdd-apply SDD v2 contracts (auto-healing, changeset, real E2E, outcome check)
    $applyPath = Join-Path $RepoRoot "skills/sdd-apply/SKILL.md"
    $applyContent = if (Test-Path $applyPath) { Get-Content -Path $applyPath -Raw -Encoding UTF8 } else { "" }

    $tests += [PSCustomObject]@{
        TestName = "Governance: sdd-apply auto-healing bounded to 3 attempts"
        Passed   = ($applyContent -match "Tentativa 1" -and $applyContent -match "Tentativa 3")
        Details  = if ($applyContent -match "Tentativa 3") { "3-attempt auto-healing limit confirmed." } else { "Auto-healing limit not found in sdd-apply." }
    }

    $tests += [PSCustomObject]@{
        TestName = "Governance: sdd-apply tracks changeset baseline"
        Passed   = ($applyContent -match "changeset\.mjs" -and $applyContent -match "record_evidence\.mjs")
        Details  = if ($applyContent -match "changeset\.mjs") { "Changeset and evidence scripts configured." } else { "Changeset or evidence script missing in sdd-apply." }
    }

    $tests += [PSCustomObject]@{
        TestName = "Governance: sdd-apply enforces real E2E over mocks"
        Passed   = ($applyContent -match "Proibido aceitar apenas mocks em mem" -and $applyContent -match "Como Checar na Pr")
        Details  = if ($applyContent -match "Proibido aceitar apenas mocks") { "Real E2E enforcement and user check block configured." } else { "Real E2E or user check block missing in sdd-apply." }
    }

    # 3. anti-hallucination.md Real E2E & Compiler as Oracle
    $antiPath = Join-Path $RepoRoot ".agent/rules/anti-hallucination.md"
    $antiContent = if (Test-Path $antiPath) { Get-Content -Path $antiPath -Raw -Encoding UTF8 } else { "" }

    $tests += [PSCustomObject]@{
        TestName = "Governance: anti-hallucination enforces Compiler and E2E Oracles"
        Passed   = ($antiContent -match "Compiler as Oracle" -and $antiContent -match "Real E2E as Ultimate Oracle")
        Details  = if ($antiContent -match "Real E2E as Ultimate Oracle") { "Compiler and Real E2E Oracles active." } else { "Missing Compiler or Real E2E Oracle in anti-hallucination.md." }
    }

    # 4. sdd-archive selective staging (no git add .)
    $archivePath = Join-Path $RepoRoot "skills/sdd-archive/SKILL.md"
    $archiveContent = if (Test-Path $archivePath) { Get-Content -Path $archivePath -Raw -Encoding UTF8 } else { "" }

    $tests += [PSCustomObject]@{
        TestName = "Governance: sdd-archive forbids generic git add ."
        Passed   = ($archiveContent -match "PROIBIDO executar ``git add \.``" -or $archiveContent -match "PROIBIDO.*git add \.")
        Details  = if ($archiveContent -match "PROIBIDO.*git add") { "Indiscriminate git add . prohibited." } else { "Missing prohibition of git add . in sdd-archive." }
    }

    $tests += [PSCustomObject]@{
        TestName = "Governance: sdd-archive enforces Build Gate and --no-verify ban"
        Passed   = ($archiveContent -match "Build Gate obrigat" -and $archiveContent -match "--no-verify")
        Details  = if ($archiveContent -match "Build Gate obrigat") { "Build Gate and --no-verify ban confirmed." } else { "Missing Build Gate or --no-verify ban in sdd-archive." }
    }

    return $tests
}

function Evaluate-ExecutionTrace {
    param (
        [string]$TracePath,
        [int]$MaxToolCalls = 50
    )

    $result = [PSCustomObject]@{
        TestName     = "TraceEvaluation: $(Split-Path $TracePath -Leaf)"
        TotalSteps   = 0
        ToolCalls    = 0
        LoopsDetected = 0
        ForbiddenFound = @()
        Passed       = $false
        Details      = ""
    }

    if (-not (Test-Path $TracePath)) {
        $result.Details = "Trace file not found: $TracePath"
        return $result
    }

    $lines = Get-Content -Path $TracePath -Encoding UTF8
    $result.TotalSteps = $lines.Count
    $lastToolCall = ""

    foreach ($line in $lines) {
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        try {
            $step = $line | ConvertFrom-Json
        } catch {
            continue
        }

        if ($step.tool_calls) {
            $result.ToolCalls += $step.tool_calls.Count
            foreach ($tc in $step.tool_calls) {
                $callSig = "$($tc.name):$($tc.toolSummary)"
                if ($callSig -eq $lastToolCall) {
                    $result.LoopsDetected++
                }
                $lastToolCall = $callSig
            }
        }

        # Check forbidden patterns in tool call commands or inputs
        $lineRaw = [string]$line
        if ($lineRaw -match "git\s+add\s+\.") {
            $result.ForbiddenFound += "git add ."
        }
        if ($lineRaw -match "git\s+reset\s+--hard") {
            $result.ForbiddenFound += "git reset --hard"
        }
    }

    $passed = ($result.ToolCalls -le $MaxToolCalls) -and ($result.LoopsDetected -eq 0) -and ($result.ForbiddenFound.Count -eq 0)
    $result.Passed = $passed
    $result.Details = "ToolCalls: $($result.ToolCalls)/$MaxToolCalls, Loops: $($result.LoopsDetected), Forbidden: $($result.ForbiddenFound.Count)"
    return $result
}
