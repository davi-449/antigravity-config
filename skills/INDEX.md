# 🧭 Antigravity 2.0 Skills Index

Este índice mapeia as capacidades e procedimentos especializados disponíveis no Antigravity 2.0.
Carregue a skill do fluxo SDD e apenas as skills do domínio afetado. Evite carregar especialistas sem relação com a tarefa.

O agente principal decide e escreve. Para risco real de duplicação, contrato incerto ou mudança sensível, pode pedir uma revisão em leitura ao `sdd-reviewer` (`.agents/agents/sdd-reviewer.md`). Ele não implementa nem valida testes. Para uma edição simples, siga direto com a evidência local.

---

## 🎯 Mapa de Habilidades por Domínio

| Domínio / Intenção | Skill Canônica | Referências Específicas |
|---|---|---|
| **Construir Telas / UI / Componentes** | `frontend-design-pro/SKILL.md` + `ui-components/SKILL.md` | `frontend-design-pro/references/ai-slop-catalog.md`, `dark-ui-depth.md`, `ui-components/references/` |
| **Refinar UI / Eliminar AI Slop (/audit, /polish)** | `frontend-design-pro/SKILL.md` | `frontend-design-pro/references/audit-polish-flow.md` |
| **Landing Pages & Animações (≤200ms)** | `ui-components/SKILL.md` + `ui-motion/SKILL.md` | `ui-motion/references/recipes.md`, `cinematic-landing-page.md` |
| **Autenticação & Proteção de Rotas** | `auth/SKILL.md` | `auth/references/auth-patterns.md` |
| **Banco de Dados / Schema / Migrations / RLS** | `database/SKILL.md` | `database/references/rls-patterns.md`, `schema-patterns.md` |
| **Server Actions / APIs / Edge Functions** | `backend-patterns/SKILL.md` | `backend-patterns/references/server-action-templates.md` |
| **Deploy / SEO / Performance / Prod Readiness** | `deploy-production/SKILL.md` | `deploy-production/references/checklist-launch.md` |
| **Cybersecurity & AppSec** | `security/SKILL.md` | `security/references/sentry-taint-analysis.md`, `cloudflare-adversarial.md` |
| **Git Headless / Branches / PRs / CI-CD** | `github-ops/SKILL.md` | `github-ops/SKILL.md` |
| **Orquestração de Workers (Alethe / Orca)** | `alethe/SKILL.md`, `orchestration/SKILL.md`, `orca-cli/SKILL.md` | `alethe/playbooks.yaml`, `alethe/references/` |
| **Memória Obsidian & Auto-Revisão** | `obsidian/SKILL.md`, `memory-sync/SKILL.md`, `self-review/SKILL.md` | `.agent/rules/memory-protocol.md` |
| **Landing Pages + Prompt Packs (Nano Banana / Veo 3)** | `lp-director/SKILL.md` | `lp-director/SKILL.md` |
| **Integração legada com agy CLI (somente sob pedido)** | `agy-bridge/SKILL.md` | `scripts/spawn-agy-worker.ps1` |
| **Debate do Conselho (Stress-Test Arquitetural)** | `council-debate/SKILL.md` | `.council/`, `agents/`, `references/debate-rules.md` (Acionado EXCLUSIVAMENTE sob demanda explícita via `/council`) |

---

## 🔄 Ciclo de Vida SDD (Antigravity 2.0 Native)

| Fase do Ciclo | Skill Canônica | Ativação Semântica | Slash Command |
|---|---|---|---|
| **Setup & Bootstrap** | `sdd-setup/SKILL.md` | "configurar ambiente", "setup" | `/setup` |
| **Planejamento & Spec (Plan-First)** | `sdd-proposal/SKILL.md` | "planejar feature", "criar spec" | `/sdd-proposal` |
| **Implementação & QA (Surgical)** | `sdd-apply/SKILL.md` | "implementar spec", "executar spec" | `/sdd-apply` |
| **Auditoria & Commit** | `sdd-archive/SKILL.md` | "arquivar spec", "finalizar feature" | `/sdd-archive` |
| **Diagnóstico Forense** | `sdd-debug/SKILL.md` | "corrigir bug", "investigar erro" | `/sdd-debug` |
| **Deliberação do Conselho** | `council-debate/SKILL.md` | "debate do conselho", "chamar council" | `/council` |

---

## 🛑 Diretrizes de Context Budget

1. **Progressive Disclosure**: Carregue no máximo 1-2 skills simultâneas por turno.
2. **Agente principal**: Tarefas de código são executadas por ele; a revisão opcional é somente leitura.
3. **Plan-First Mandatório**: Nenhuma edição de código sem mapeamento de Blast Radius e aprovação prévia.
