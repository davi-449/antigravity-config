# scripts/run-test-matrix.ps1
# Dual-Mode Test Runner:
#   1) Fase 1: Non-Destructive Dry-Run (0 mutacoes no repo e no sistema)
#   2) Fase 2: Destructive Ephemeral Sandbox + Double-Run Idempotency (cria, testa mutacoes, checa idempotencia 2x e destroi apenas o sandbox)

[CmdletBinding()]
param(
    [switch]$SkipDestructive,
    [switch]$KeepSandbox
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Split-Path -Parent $scriptDir
$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())

function Assert-SandboxPath {
    param([string]$PathToVerify)
    $full = [IO.Path]::GetFullPath($PathToVerify)
    $leaf = Split-Path -Leaf $full
    if (-not $full.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase) -or -not $leaf.StartsWith("agy-sandbox-", [StringComparison]::OrdinalIgnoreCase)) {
        throw "SAFETY BLOCK: Caminho '$full' nao e um sandbox efemero valido sob '$tempRoot'."
    }
}

$results = [Collections.Generic.List[object]]::new()

function Add-CheckResult {
    param([string]$Phase, [string]$Check, [string]$Expected, [string]$Actual, [bool]$Passed)
    $results.Add([PSCustomObject]@{
        Fase               = $Phase
        Check              = $Check
        Resultado_Esperado = $Expected
        Obtido             = $Actual
        Status             = if ($Passed) { "PASS" } else { "FAIL" }
    })
}

Write-Host "`n=======================================================" -ForegroundColor Cyan
Write-Host "   Antigravity Dual-Mode Test Matrix" -ForegroundColor Cyan
Write-Host "=======================================================" -ForegroundColor Cyan

# -------------------------------------------------------
# FASE 1: Non-Destructive Dry-Run
# -------------------------------------------------------
Write-Host "`n[FASE 1] Non-Destructive Dry-Run (sem alteracoes)..." -ForegroundColor Yellow

$statusBefore = (& git -C $repoRoot status --porcelain 2>$null) -join "`n"
$fakeGlobal = Join-Path $tempRoot ("agy-dryrun-target-" + [guid]::NewGuid().ToString("N"))

& "$scriptDir\sync-global.ps1" -GlobalConfigPath $fakeGlobal -DryRun *> $null
$syncDryExit = $LASTEXITCODE
$fakeExists = Test-Path -LiteralPath $fakeGlobal
if ($fakeExists) { Remove-Item -LiteralPath $fakeGlobal -Recurse -Force -ErrorAction SilentlyContinue }

Add-CheckResult -Phase "1-DryRun" -Check "sync-global.ps1 -DryRun" `
    -Expected "Exit 0 e 0 arquivos criados" `
    -Actual "Exit $syncDryExit, alvo criado=$fakeExists" `
    -Passed (($syncDryExit -eq 0) -and (-not $fakeExists))

& "$scriptDir\run-evals.ps1" -DryRun *> $null
$evalDryExit = $LASTEXITCODE
Add-CheckResult -Phase "1-DryRun" -Check "run-evals.ps1 -DryRun" `
    -Expected "Exit 0 e AUDIT_PASSED" `
    -Actual "Exit $evalDryExit" `
    -Passed ($evalDryExit -eq 0)

$statusAfter = (& git -C $repoRoot status --porcelain 2>$null) -join "`n"
$repoUntouched = ($statusBefore -eq $statusAfter)
Add-CheckResult -Phase "1-DryRun" -Check "Integridade do Repo" `
    -Expected "0 alteracoes em git status" `
    -Actual $(if ($repoUntouched) { "0 alteracoes" } else { "git status mudou!" }) `
    -Passed $repoUntouched

# -------------------------------------------------------
# FASE 2: Destructive Ephemeral Sandbox + Idempotency
# -------------------------------------------------------
if (-not $SkipDestructive) {
    Write-Host "`n[FASE 2] Destructive Ephemeral Sandbox + Double-Run..." -ForegroundColor Yellow

    $sandboxRoot = Join-Path $tempRoot ("agy-sandbox-" + [guid]::NewGuid().ToString("N"))
    Assert-SandboxPath -PathToVerify $sandboxRoot

    try {
        New-Item -ItemType Directory -Path $sandboxRoot -Force | Out-Null
        $sandboxGlobal = Join-Path $sandboxRoot "global"

        # 2a. Config safety suite (testa atualizacao segura + preservacao de conflitos em temp)
        $safetyJson = (& powershell -NoProfile -ExecutionPolicy Bypass -File "$repoRoot\tests\config-safety\run.ps1") | Out-String
        $safetyExit = $LASTEXITCODE
        $safetyObj = $safetyJson | ConvertFrom-Json
        Add-CheckResult -Phase "2-Sandbox" -Check "tests/config-safety/run.ps1" `
            -Expected "status=PASSOU (Exit 0)" `
            -Actual "status=$($safetyObj.status) (Exit $safetyExit)" `
            -Passed (($safetyExit -eq 0) -and ($safetyObj.status -eq "PASSOU"))

        # 2b. Double-Run Idempotency Check (captura stream 6 Write-Host + verifica arquivos reais)
        $run1Log = (& "$scriptDir\sync-global.ps1" -GlobalConfigPath $sandboxGlobal 6>&1) | Out-String
        $run1Exit = $LASTEXITCODE
        $run1Synced = if ($run1Log -match "Files synced:\s+(\d+)") { [int]$Matches[1] } else { -1 }
        $countAfterRun1 = (Get-ChildItem -Path $sandboxGlobal -Recurse -File).Count

        $run2Log = (& "$scriptDir\sync-global.ps1" -GlobalConfigPath $sandboxGlobal 6>&1) | Out-String
        $run2Exit = $LASTEXITCODE
        $run2Synced = if ($run2Log -match "Files synced:\s+(\d+)") { [int]$Matches[1] } else { -1 }
        $countAfterRun2 = (Get-ChildItem -Path $sandboxGlobal -Recurse -File).Count

        Add-CheckResult -Phase "2-Sandbox" -Check "Double-Run Idempotency (Run 1 -> Run 2)" `
            -Expected "Run1 > 0 synced; Run2 == 0 synced; contagem estavel" `
            -Actual "Run1=$run1Synced ($countAfterRun1 files, Exit $run1Exit); Run2=$run2Synced ($countAfterRun2 files, Exit $run2Exit)" `
            -Passed (($run1Exit -eq 0) -and ($run2Exit -eq 0) -and ($run1Synced -gt 0) -and ($run2Synced -eq 0) -and ($countAfterRun1 -eq $countAfterRun2))
    }
    finally {
        if (-not $KeepSandbox -and (Test-Path -LiteralPath $sandboxRoot)) {
            Assert-SandboxPath -PathToVerify $sandboxRoot
            Remove-Item -LiteralPath $sandboxRoot -Recurse -Force
        }
    }

    $cleanedUp = $KeepSandbox -or (-not (Test-Path -LiteralPath $sandboxRoot))
    Add-CheckResult -Phase "2-Sandbox" -Check "Sandbox Teardown" `
        -Expected "Sandbox destruido ao final" `
        -Actual $(if ($cleanedUp) { "Removido com seguranca" } else { "Sandbox ainda existe!" }) `
        -Passed $cleanedUp
}

# -------------------------------------------------------
# Resumo Final
# -------------------------------------------------------
Write-Host "`n--- Resultado Esperado vs. Obtido ---" -ForegroundColor Cyan
$results | Format-Table -AutoSize

$failed = @($results | Where-Object { $_.Status -ne "PASS" })
if ($failed.Count -gt 0) {
    Write-Host "FALHA: $($failed.Count) check(s) falharam." -ForegroundColor Red
    exit 1
}

Write-Host "TUDO APROVADO ($($results.Count)/$($results.Count) checks)." -ForegroundColor Green
exit 0
