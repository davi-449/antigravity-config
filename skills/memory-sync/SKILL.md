---
name: memory-sync
description: >-
  Sincronização automática de memória Obsidian entre sessões. Use esta skill
  no início de qualquer sessão de trabalho para carregar contexto de sessões
  anteriores, ou quando o agente precisar verificar o que já foi aprendido.
triggers: [memória, memory, sync, sessão, contexto, continuidade, lembrar]
---

# Memory Sync — Continuidade Entre Sessões

## Quando Usar
- **Início de sessão:** Antes de começar qualquer task
- **Mudança de módulo:** Ao pular de frontend para backend ou vice-versa
- **Antes de propor:** Sempre antes de um `/vibe-proposal`

## Passos

### 1. Detectar Projeto
Verificar se `.agent/memory/` existe no workspace atual:
```
find_by_name: pattern="memory", SearchDirectory=".agent/"
```

### 2. Ler Memória Relevante
Baseado na task atual, ler APENAS os arquivos relevantes (máx 3):

| Se a task envolve | Leia |
|---|---|
| UI / Componentes / Telas | `.agent/memory/ui.md` |
| Banco / Supabase / RPC / Migration | `.agent/memory/supabase.md` |
| Autenticação / Sessão / Permissão | `.agent/memory/auth.md` |
| Deploy / VPS / DNS / CI-CD | `.agent/memory/infra.md` |
| Regras de negócio / domínio | `.agent/memory/domain.md` |

### 3. Extrair Insights Acionáveis
De cada arquivo lido, extrair:
- ✅ Padrões a seguir
- ❌ Anti-patterns a evitar
- 🔧 Decisões arquiteturais já tomadas
- ⚠️ Riscos conhecidos

### 4. Aplicar no Contexto Atual
Incorporar os insights extraídos antes de propor ou implementar qualquer coisa.

## Regras de Qualidade
- **Nunca carregue todos os arquivos** — context budget de 3
- **Nunca assuma que lembra** — a memória está nos arquivos, não no contexto
- **Se a memória contradiz o código atual**, o código é a verdade — atualize a memória
