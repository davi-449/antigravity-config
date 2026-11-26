---
name: sdd-proposal
description: "Planejamento estruturado SDD v2. Consulta especialistas persistentes, gera scouts verificados, aloca ID seguro multi-worktree, cria spec formal, sincroniza issues e aplica Hard Stop."
triggers: [proposal, planejar, criar spec, sdd-proposal, vibe-proposal]
---

# SDD Proposal — Planejamento com Especialistas Persistentes & Issues

<skill>
<overview>
Planejamento formal do ciclo SDD v2. Aloca IDs livres sem colisão em worktrees, consulta o roster de especialistas persistentes via score contextual, valida relatórios de scout contra alucinações, gera os documentos de especificação, registra o ciclo de issues (GitHub ou Markdown) e aciona o Hard Stop.
</overview>

<guardrails>
- <rule type="mandatory">Só especificação e issues. Não escreva código de produção no proposal.</rule>
- <rule type="mandatory">O texto da skill é 100% agnóstico de domínio — sem papéis hardcoded.</rule>
- <rule type="mandatory">Governança mandatória de subagentes: se k >= 1 no match_roster, o líder é expressamente proibido de planejar em modo direto ou gerar scouts sintéticos; DEVE disparar subagentes via invoke_subagent.</rule>
- <rule type="mandatory">Validação estrita de scouts: todo scout deve ter front-matter válido, <= 40 linhas e âncoras físicas reais.</rule>
- <rule type="mandatory">Critérios de aceite E2E obrigatórios: tarefas que tocam infraestrutura, navegadores, banco de dados ou APIs externas DEVEM conter comandos de validação real no ambiente vivo (E2E / Probe Real). Proibido critérios baseados apenas em mocks simulados.</rule>
- <rule type="mandatory">Hard Stop absoluto ao final do proposal. Aguarde a invocação do apply pelo usuário.</rule>
</guardrails>

<steps>
<step number="0" name="Alocação de ID Seguro">
Determine o próximo ID livre varrendo o workspace atual e todas as worktrees ativas:
```bash
node "$HOME/.gemini/config/skills/sdd-proposal/scripts/next_spec_id.mjs"
# ou 'node tools/sdd/sdd-proposal/scripts/next_spec_id.mjs' se vendorizado localmente
```
Crie a pasta da spec: `specs/<id>-<slug>/`.
</step>

<step number="1" name="Match do Roster & Scouts de Especialistas (WS-A)">
1. **Roteamento Contextual:**
   Avalie a demanda contra o roster ativo:
   ```bash
   node "$HOME/.gemini/config/skills/sdd-proposal/scripts/match_roster.mjs" "<demanda do usuário>"
   ```
   - `k = 0`: Líder planeja solo (registra aviso explícito de roster-gap no proposal).
   - `k >= 1`: **MANDATÓRIO — DISPARO DE SUBAGENTES:** Para cada especialista com score compatível ($k \ge 1$, máximo 5), o líder é PROIBIDO de atuar em modo direto e DEVE obrigatoriamente despachar a investigação via ferramenta `invoke_subagent`.

2. **Invocação dos Especialistas via `invoke_subagent`:**
   Para cada `<id>` selecionado, execute a tool call:
   ```json
   invoke_subagent({
     "TypeName": "self",
     "Role": "Especialista <id>",
     "Prompt": "Você é o especialista <id>. Leia suas diretrizes em .agent/specialists/<id>/SPECIALIST.md e sua memória em .agent/memory/specialists/<id>.md. Investigue a demanda: '<demanda>' dentro do seu escopo de arquivos. Escreva seu relatório de scout em specs/<id>/scouts/scout_<id>.md (estritamente <= 40 linhas, com diagnóstico, recomendação e âncoras reais arquivo:linha).",
     "Workspace": "inherit"
   })
   ```
   Reuso de sessão: A ativação consulta `.agent/specialists/registry.local.json` para preservar sessões vivas.

3. **Entrega e Verificação do Scout:**
   Cada especialista consultado entrega seu relatório em `specs/<id>/scouts/scout_<id>.md`.
   O líder valida com o oráculo determinístico:
   ```bash
   node "$HOME/.gemini/config/skills/sdd-proposal/scripts/verify_scout.mjs" specs/<id>/scouts/scout_<id>.md
   ```
   Reprova se exceder 40 linhas ou contiver âncoras inexistentes no repositório.
</step>

<step number="2" name="Geração dos Documentos da Spec">
O líder consolida o plano em `specs/<id>/`:

1. **`proposal.md`** (seguindo `skills/sdd-proposal/templates/proposal-template.md`):
   - Tipo de Demanda (`Nova Feature | Correção | Alteração`)
   - **O que EU QUERO (Goals mensuráveis)** e **O que EU NÃO QUERO (Non-Goals explícitos)**
   - Tabela **Do Pedido ao Resultado Esperado (Pré → Pós → Como Checar)** ligando cada item ao estado atual, resultado observável e comando de verificação
   - Especialistas envolvidos + Riscos e mitigação

2. **`design.md`**:
   - Fluxo de dados e arquitetura
   - Contratos e interfaces (copiadas do código real, sem fabricação)
   - Mapeamento de arquivos afetados

3. **`spec-plan.md`**:
   - Divisão em tarefas atômicas atribuídas:
     - `- [ ] [SPECIALIST:<id>] **T<n> — <título>**`
     - `- [ ] [LEAD] **T<n> — <título>**` (para arquivos compartilhados e integração)
   - Critérios de aceite com comando determinístico:
     `- **Aceite (E2E Obrigatório):** <comando determinístico que testa o fluxo real de ponta a ponta (E2E, probe live ou execução física)>`

4. **Sincronização de Issues (WS-B):**
   ```bash
   node "$HOME/.gemini/config/skills/sdd-proposal/scripts/sync_issues.mjs" <id>
   # ou 'node tools/sdd/sdd-proposal/scripts/sync_issues.mjs <id>' se vendorizado localmente
   ```
   Gera issues rastreáveis no GitHub (ou em `issues.md`/`issues.json` em modo offline) com marcadores de idempotência `<!-- sdd:spec=<id> task=<n> -->`.
</step>

<step number="3" name="Hard Stop">
Apresente o resumo da spec gerada, a lista de especialistas ativados, as issues criadas e PARE imediatamente.

> "Spec `<id>` planejada com sucesso. Para implementar: `/sdd-apply <id>`."
</step>
</steps>
</skill>
