---
name: self-review
description: >-
  Auto-revisão de código antes de entregar ao usuário. Checklist de 9 pontos
  baseado em enterprise case studies (GitLab, Devin) e validação E2E real. Use esta skill antes de
  marcar qualquer task como completa ou antes de commitar código.
triggers: [review, revisão, qualidade, checklist, verificar, validar, self-review]
---

# Self-Review — Auto-Revisão de Qualidade

## Quando Usar
- Antes de marcar qualquer task como ✅ completa
- Antes de um `/vibe-archive` (commit)
- Quando o user pedir "revisa" ou "verifica"

## Checklist de 9 Pontos

### 1. ✅ Imports Válidos
```
Para cada import no código novo:
- Pacote externo → verificar em package.json / requirements.txt
- Módulo local → verificar que o arquivo existe (find_by_name)
- Named export → verificar que a função/tipo é realmente exportada (grep_search)
```

### 2. ✅ Tipos Reais
```
Para cada tipo/interface usada:
- Verificar que o tipo existe no código real (não inventado)
- Verificar que as props/campos estão corretos
- Verificar que os tipos de retorno batem com o uso
```

### 3. ✅ Build Gate
```bash
# Para projetos TypeScript/Next.js:
npx tsc --noEmit
npm run build

# Para projetos Python:
python -m py_compile <arquivo>
```
Se o build falhar, a task NÃO está completa.

### 4. ✅ Sem Duplicação
```
Verificar que não criamos:
- Componente que já existia
- Função utilitária que já existia
- Hook que já existia
- Tabela/migration que já existia
```

### 5. ✅ Sem Placeholders
```
Buscar no código novo:
- "// TODO" (proibido em entregas finais)
- "// ... existing" (proibido sempre)
- "// implement later" (proibido sempre)
- Funções vazias ou com throw new Error("Not implemented")
```

### 6. ✅ .gitignore Seguro
```
Verificar que NÃO estão staged:
- .env / .env.* (credenciais)
- node_modules/
- .next/ / dist/ / build/
- .agent/.env_agent
```

### 7. ✅ Conventional Commit
```
Formato: <type>(<scope>): <descrição>
Tipos: feat, fix, refactor, docs, chore, test
Escopo: módulo afetado
Descrição: imperativo, conciso, em inglês
```

### 8. ✅ Memória Atualizada
```
Se a task gerou aprendizados novos:
- Atualizar .agent/memory/<categoria>.md
- Formato: ## [data] — [Feature/Bug: desc]
```

### 9. ✅ Validação E2E Real (Anti-Mock Illusion)
```
Para qualquer código que envolva navegadores, rede, banco ou serviços:
- O teste executado foi REAL ou apenas uma simulação com mocks em memória?
- O probe executou no ambiente físico (local ou VPS via SSH) e comprovou o funcionamento real com dados reais?
- Se o teste foi apenas um mock sintético simulando DOM/rede: PARE. Crie e execute o probe real antes de entregar.
```

## Resultado
Após passar nos 9 pontos, o código está pronto para entrega/commit.
Se qualquer ponto falhar, corrigir ANTES de entregar.
