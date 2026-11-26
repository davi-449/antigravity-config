# Proposal — Spec 001: Dual Dry-Run, Idempotência & Clareza de Resultado Esperado

> **Roster Gap Notice:** `match_roster.mjs` retornou `k = 0` (`mode: solo`, `hasRosterGap: true`) pois este repositório não possui `.agent/specialists/`. Planejamento conduzido pelo líder com base no código real e em referências de engenharia (Google Design Docs, Anthropic *Building Effective Agents / Demystifying Evals* e testes em *Ephemeral Sandboxes*).

## 1. Tipo de Demanda
- [ ] Nova Feature
- [x] Melhoria / Evolução de Fluxo Existente (Testes, `run`, `sdd-proposal`, `sdd-apply`)

## 2. O que EU QUERO (Goals — Escopo Mensurável)
1. **Dois modos explícitos de Dry-Run nos testes e runners (`scripts/run-test-matrix.ps1`):**
   - **Modo 1 — Sem Destruição (`-DryRun`):** executa checagens e simulação sem criar, alterar ou apagar nenhum arquivo (`0` diffs no workspace e no `~/.gemini/config`).
   - **Modo 2 — Com Destruição em Sandbox Efêmero (`-SandboxRun`) + Double-Run de Idempotência:** cria uma pasta temporária descartável (`$env:TEMP\agy-sandbox-<guid>`), executa os scripts de verdade (criação, atualização, conflito e limpeza), roda uma **2ª vez seguida** no mesmo sandbox para provar idempotência (`0` mutações extras no Run 2), e destrói o sandbox ao final.
2. **Proposal claro para nova feature, correção ou alteração (`sdd-proposal`):**
   - Padrão inspirado em **Google Design Docs** (*Goals* mensuráveis + *Non-Goals* explícitos — descartando o que *poderia* entrar mas está fora desta entrega) + **Baseline Pré-Implementação** (estado atual antes de mexer).
3. **Verificação fácil de "Sabe o que quer → Resultado Esperado → Como Checar" (Pré e Pós-Implementação):**
   - Baseado no princípio de **Ground Truth** (Anthropic): cada item pedido nasce no `proposal.md` ligado a um **Resultado Esperado observável** (exit code, arquivo, hash ou output real) e ao **comando exato para conferir**.
   - No `sdd-apply`, o Hard Stop final entrega a tabela **`Como Checar na Prática (Resultado Esperado vs. Obtido)`** pronta para conferência humana em segundos.

## 3. O que EU NÃO QUERO (Non-Goals — Fora de Escopo nesta Entrega)
*(Seguindo a prática de Google Design Docs: itens plausíveis que estão deliberadamente fora desta iteração para manter simplicidade.)*
- ❌ **Não quero** rodar testes destrutivos direto sobre `C:\Users\User\.gemini\config` ou sobre projetos reais sem isolamento em sandbox efêmero.
- ❌ **Não quero** criar um framework complexo de orquestração ou containers Docker para testar scripts PowerShell locais (Anthropic: *preferir workflows simples antes de agentes/infra pesada*).
- ❌ **Não quero** apagar ou sobrescrever as 13 skills de domínio já existentes no repositório.
- ❌ **Não quero** critérios de aceite baseados em mocks quando houver script real para executar, nem alterar código fora dos arquivos listados no `design.md`.

## 4. Do Pedido ao Resultado Esperado (Pré → Pós → Como Checar)

| # | O que eu quero | Estado Atual (Pré-Implementação) | Resultado Esperado (Pós-Implementação) | Como Checar (Comando / Ação) |
|---|---|---|---|---|
| 1 | Dry-run sem destruição + com destruição em sandbox + idempotência | `tests/config-safety/run.ps1` já usa temp, mas não há runner unificado com os 2 modos explícitos nem double-run de idempotência | `scripts/run-test-matrix.ps1` roda **Fase 1 (Sem Destruição)** + **Fase 2 (Sandbox Destrutivo + Double-Run)**, passa 100% e limpa o sandbox no `finally` | `powershell -ExecutionPolicy Bypass -File scripts/run-test-matrix.ps1` |
| 2 | Eval harness compatível com SDD v2 | `scripts/run-evals.ps1` falha (7/33) porque checa strings antigas de SDD v1 | `scripts/run-evals.ps1` valida regras e skills SDD v2 com **100% PASS (`AUDIT_PASSED`)** | `powershell -ExecutionPolicy Bypass -File scripts/run-evals.ps1` |
| 3 | Proposal claro (Nova/Correção/Alteração + Quero/Não Quero + Resultado Esperado) | `skills/sdd-proposal/SKILL.md` pede problema/solução/riscos sem Non-Goals nem matriz pré/pós | `sdd-proposal` usa `templates/proposal-template.md` exigindo Tipo, Goals, Non-Goals e matriz `Quero -> Pré -> Resultado Esperado -> Como Checar` | Ler `skills/sdd-proposal/SKILL.md` e `skills/sdd-proposal/templates/proposal-template.md` |
| 4 | Checagem fácil pré e pós-implementação | `sdd-apply` grava `evidence/t<n>.md`, mas não resume ao usuário como conferir o esperado | `sdd-apply` entrega no Hard Stop o bloco `Resultado Esperado vs. Obtido` com comandos exatos para o usuário rodar | Ler `skills/sdd-apply/SKILL.md` |

## 5. Riscos e Mitigação
- **Risco:** Teardown destrutivo atingir caminho fora da pasta temporária.
  - **Mitigação:** Guardrail `Assert-SandboxPath` verificando que o caminho começa com `[IO.Path]::GetTempPath()` + prefixo `agy-sandbox-` antes de qualquer `Remove-Item`, executado dentro de `try { ... } finally { ... }`.
- **Risco:** Atualizar `sdd-proposal` / `sdd-apply` no repo e esquecer de propagar ao global.
  - **Mitigação:** Validar `scripts/sync-global.ps1 -DryRun` ao final do `apply`.
