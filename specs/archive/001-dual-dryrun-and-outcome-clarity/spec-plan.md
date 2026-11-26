# Spec Plan — Spec 001: Dual Dry-Run, Idempotência & Clareza de Resultado Esperado

> **Modo:** `[LEAD]` (solo — `k = 0` no `match_roster.mjs`).

## Tarefas

- [x] [LEAD] **T1 — Criar `scripts/run-test-matrix.ps1` (Sem Destruição + Sandbox Destrutivo + Double-Run)**
  - Implementar Fase 1 (`-DryRun` sem mutação) e Fase 2 (Sandbox efêmero em `$env:TEMP\agy-sandbox-*` com `Assert-SandboxPath`, `try/finally` teardown e Double-Run Idempotency Check).
  - **Aceite (E2E Obrigatório):** `powershell -ExecutionPolicy Bypass -File scripts/run-test-matrix.ps1` (exit code 0, tabela mostrando Fase 1 + Fase 2 + Idempotência aprovadas e sandbox removido).

- [x] [LEAD] **T2 — Atualizar `tests/eval-harness/` para SDD v2**
  - Atualizar `tests/eval-harness/fixtures/*.json` e `tests/eval-harness/graders/deterministic_graders.ps1` para validar os contratos reais do SDD v2 e do `anti-hallucination.md`.
  - **Aceite (E2E Obrigatório):** `powershell -ExecutionPolicy Bypass -File scripts/run-evals.ps1` (100% PASS, `AUDIT_PASSED`).

- [x] [LEAD] **T3 — Evoluir `sdd-proposal` com template "Quero / Não Quero / Resultado Esperado"**
  - Criar `skills/sdd-proposal/templates/proposal-template.md` (cobrindo Nova Feature, Correção e Alteração + Goals/Non-Goals + matriz Pré/Pós/Como Checar) e referenciá-lo em `skills/sdd-proposal/SKILL.md`.
  - **Aceite (E2E Obrigatório):** `powershell -ExecutionPolicy Bypass -File scripts/run-evals.ps1` validando presença das diretrizes e existência do template.

- [x] [LEAD] **T4 — Evoluir `sdd-apply` com bloco "Como Checar na Prática (Resultado Esperado vs. Obtido)"**
  - Atualizar o Hard Stop em `skills/sdd-apply/SKILL.md` para exigir a entrega da tabela `O que foi pedido | Resultado Esperado | Como Checar | Obtido`.
  - **Aceite (E2E Obrigatório):** `powershell -ExecutionPolicy Bypass -File scripts/run-evals.ps1` e `powershell -ExecutionPolicy Bypass -File tests/config-safety/run.ps1` aprovados.

- [x] [LEAD] **T5 — Documentar `run-test-matrix.ps1` no `README.md` e validar `sync-global.ps1 -DryRun`**
  - Atualizar `README.md` e executar a matriz completa + `sync-global.ps1 -DryRun`.
  - **Aceite (E2E Obrigatório):** `powershell -ExecutionPolicy Bypass -File scripts/run-test-matrix.ps1` com exit code 0.
