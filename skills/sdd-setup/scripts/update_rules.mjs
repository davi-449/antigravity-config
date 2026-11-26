#!/usr/bin/env node
// @ts-check
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { writeManagedBlock } from '../../lib/managed-block.mjs';

const blockContent = [
  '## Especialistas Persistentes do Roster (SDD v2)',
  '- **Ativação Mandatória de Subagentes:** No `/sdd-proposal` e no `/sdd-apply`, quando houver especialista compatível ($k \\ge 1$), é terminantemente PROIBIDO ao líder atuar em modo direto ou sintetizar o trabalho do especialista. O líder DEVE obrigatoriamente despachar a investigação/tarefa via `invoke_subagent` ou `alethe`.',
  '- **Scouts Verificados (Proposal):** Cada especialista identificado DEVE ser despachado via ferramenta `invoke_subagent` (com seu `SPECIALIST.md` e memória) para investigar e produzir `specs/<id>/scouts/scout_<id>.md` (<= 40 linhas, âncoras reais no repo) validado por `verify_scout.mjs`.',
  '- **Implementação por Especialistas (Apply):** Tarefas `[SPECIALIST:<id>]` DEVEM ser delegadas a subagente em sessão/worktree isolada; é vedada a execução direta pelo líder sem evidência de despacho. O líder atua apenas nas tarefas `[LEAD]` (integração e arquitetura global).',
  '- Concorrência máxima em fan-out: <= 5 especialistas simultâneos.',
  '- O agente líder detém a autoridade única de integração, build gate global e commits.',
  '- Especialistas operam em worktrees isoladas ou devolvem deltas; nunca editam memória compartilhada diretamente.',
].join('\n');

const targets = [
  resolve(process.cwd(), '.agent/rules/ia.md'),
  'C:\\Users\\User\\.gemini\\config\\rules\\ia.md',
];

for (const target of targets) {
  if (existsSync(target)) {
    const content = readFileSync(target, 'utf-8');
    const updated = writeManagedBlock(content, blockContent, 'specialists-governance');
    writeFileSync(target, updated, 'utf-8');
    console.log(`Updated managed block in: ${target}`);
  }
}
