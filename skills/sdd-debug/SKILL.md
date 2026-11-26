---
name: sdd-debug
description: "Diagnóstico e correção de bugs. Inspeciona logs reais, consulta banco via SQL, formula hipóteses e executa repair em até 3 tentativas."
triggers: [debug, corrigir, erro, bug, sdd-debug, vibe-debug]
---

# SDD Debug — Diagnóstico & Correção

## Regras
- **Evidência primeiro.** Pesquise logs e banco antes de tentar corrigir.
- **Máximo 3 tentativas.** Na 4ª → `git reset --hard HEAD` + notificar o usuário.
- **Registre na memória.** Após solucionar, escreva a lição em `.agent/memory/<modulo>.md`.

## Passos

### 1. Localizar Falha
```
grep_search "<termo do erro>" src/
graphify explain "<modulo-com-bug>"
```

### 2. Coletar Evidências
- **Next.js:** stderr do build/dev, `.next/server/`
- **Supabase:** `supabase logs --service api/auth`, `supabase functions logs <fn>`
- **SQL direto:** Inspecione colunas, tipos, RLS policies

### 3. Formular Hipóteses
Ordene as 3 causas mais prováveis com base nas evidências:
1. **Alta probabilidade:** Causa raiz sustentada pelos logs
2. **Média:** Causa secundária
3. **Baixa:** Edge case

### 4. Repair (máx 3 tentativas)
- Tentativa 1 → Hipótese 1. Se resolveu → [RESOLVED]
- Tentativa 2 → Reverta e aplique Hipótese 2
- Tentativa 3 → Abordagem alternativa
- Tentativa 4 → `git reset --hard HEAD` + pare + apresente diagnóstico ao usuário

### 5. Registrar na Memória
```markdown
## [YYYY-MM-DD] — Bug: [Nome]
**Contexto:** O que causou a falha.
**Regra aprendida:** O que nunca deve ser feito/esquecido.
**Não fazer:** Anti-pattern identificado.
```
