# Design — Spec 001: Dual Dry-Run, Idempotência & Clareza de Resultado Esperado

## 1. Embasamento Técnico
- **Google Design Docs (*Goals & Non-Goals*):** Separa objetivos mensuráveis do que é explicitamente descartado na iteração, evitando *scope creep* antes de escrever código.
- **Anthropic (*Building Effective Agents* & *Demystifying Evals*):** Toda etapa valida *ground truth* real do ambiente (exit code, contagem de arquivos, hash SHA256, `git status`) em vez de depender de afirmações subjetivas.
- **Ephemeral Sandboxes & Double-Run Idempotency:** Scripts com potencial destrutivo passam primeiro por simulação read-only (`-DryRun`) e depois por execução real em sandbox descartável rodando **2x seguidas** (Run 1 aplica/atualiza; Run 2 prova `0` mutações extras = idempotente), com limpeza garantida em bloco `finally`.

## 2. Arquitetura da Solução

### A. Runner Unificado `scripts/run-test-matrix.ps1`
- **Parâmetros:** `[-SkipDestructive]`, `[-KeepSandbox]` (opcional para debug).
- **Fase 1 — Non-Destructive Dry-Run:**
  - Captura snapshot de `git status --porcelain` no repo.
  - Executa `scripts/sync-global.ps1 -DryRun` (apontando para um alvo fake em `$env:TEMP` que não deve ser criado) e `scripts/run-evals.ps1 -DryRun`.
  - Confirma que **nenhum arquivo foi criado ou modificado**.
- **Fase 2 — Destructive Ephemeral Sandbox + Double-Run:**
  - Cria `$sandboxRoot = Join-Path ([IO.Path]::GetTempPath()) ("agy-sandbox-" + [guid]::NewGuid().ToString("N"))`.
  - Trava `Assert-SandboxPath`: aborta se não estiver dentro de `GetTempPath()` com prefixo `agy-sandbox-`.
  - Dentro de `try { ... } finally { ... }`:
    - Roda `tests/config-safety/run.ps1` (que já valida criação, atualização de versão prévia e preservação de conflitos).
    - **Double-Run Idempotency Check:** roda `sync-global.ps1` uma 1ª vez sobre um `$sandboxGlobal` limpo (esperado: `Files synced > 0`), e imediatamente uma **2ª vez** (esperado: `Files synced == 0`, `Conflicts == 0`, todos os hashes preservados).
  - No `finally`: remove `$sandboxRoot` recursivamente (salvo se `-KeepSandbox` foi passado) e confirma remoção.
- **Saída Final:** Tabela legível `Fase | Check | Resultado Esperado | Obtido | Status`.

### B. Atualização de `tests/eval-harness/` para SDD v2
- Manter o rigor do schema e dos graders em `tests/eval-harness/graders/deterministic_graders.ps1` e `tests/eval-harness/fixtures/*.json`, atualizando os alvos para refletir os contratos atuais do **SDD v2** (Hard Stop, `changeset.mjs`, `record_evidence.mjs`, `verify_scout.mjs`, `Real E2E as Ultimate Oracle`, `O que EU QUERO` / `O que EU NÃO QUERO` e `Como Checar`).

### C. Evolução de `sdd-proposal` e `sdd-apply`
- **`skills/sdd-proposal/templates/proposal-template.md`:** template enxuto cobrindo `[Nova Feature | Correção | Alteração]`, `O que EU QUERO (Goals)`, `O que EU NÃO QUERO (Non-Goals)` e tabela `Pedido -> Pré -> Resultado Esperado -> Como Checar`.
- **`skills/sdd-proposal/SKILL.md`:** aponta para o template no Step 2 e exige a tabela de resultado esperado antes do Hard Stop.
- **`skills/sdd-apply/SKILL.md`:** exige no Hard Stop final a entrega do bloco `Como Checar na Prática (Resultado Esperado vs. Obtido)` com comandos copiáveis para o usuário.

## 3. Arquivos Afetados
- `scripts/run-test-matrix.ps1` *(novo)*
- `tests/eval-harness/fixtures/*.json` *(atualização SDD v2)*
- `tests/eval-harness/graders/deterministic_graders.ps1` *(atualização SDD v2)*
- `skills/sdd-proposal/templates/proposal-template.md` *(novo)*
- `skills/sdd-proposal/SKILL.md` *(edição pontual)*
- `skills/sdd-apply/SKILL.md` *(edição pontual)*
- `README.md` *(documentar `run-test-matrix.ps1`)*
