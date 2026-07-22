---
description: Do pedido ao PR verde, sozinho — PRD→SPEC→Sprints→Tarefas, squad dinâmico, multiagente. /auto tem 1 gate; /auto+ e /auto noite vão direto até o PR completo sem parar
---

Use a skill `auto`.

Argumento: $ARGUMENTS — descrição livre do que você quer, ou um subcomando: `+ <pedido>`
(sem gate), `noite <pedido>` (sem gate, contínuo), `opencode <pedido>` (executa no OpenCode),
`ralph <pedido>` (loop auto-corretivo), `status`, `retomar`, `pausar`.

**Variantes de gate:**
- `/auto <pedido>` → planeja, **mostra o backlog e PARA** aguardando `/aprovar`, depois executa.
- `/auto+ <pedido>` ou "faça até finalizar"/"vai direto" → **sem gate**: planeja e já executa
  até o PR completo. Só interrompe em ambiguidade que muda a direção (1 pergunta) ou ação 🔴.
- `/auto noite <pedido>` → igual ao `+`, contínuo, enfileira 🔴 em pendências.

**Motor de execução (o cérebro é SEMPRE o Claude):**
- **Padrão = `claude`** — cada agente herda o modelo da sessão. Planeja e executa no Claude.
- **`/auto opencode <pedido>`** → planeja no Claude, executa no OpenCode (ver skill
  `roteador-opencode`). O Claude supervisiona, garante os guardrails e reassume pro PR verde.
- **`/auto ralph <pedido>`** → liga o loop auto-corretivo (plugin `ralph-loop`, opcional).

Se vazio, pergunte: **"O que você quer que eu construa de ponta a ponta? Descreva como falaria
com um amigo — eu planejo em sprints, mostro pra você aprovar uma vez, e executo sozinho até o
PR verde."**

Fluxo: **PLANEJAR** (PRD + SPEC + squad + sprints/tarefas em `.claude/auto-state.json`) →
**GATE** (só no `/auto`; pulado no `+`/`noite`) → **EXECUTAR** (multiagente, quality gate +
review adversarial em paralelo, commit por tarefa, push, PR verde sem merge) → **ENCERRAR**
(resumo em linguagem de produto + pendências + próximo passo: merge → `/fechar-deploy`).

**O que é autônomo:** planejar, codar, testar, revisar, corrigir, commitar/push/abrir PR, e
aplicar migrações 🟢/🟡 num ambiente de preview isolado. **O que SÓ você faz:** dar **merge** na
branch principal e aprovar ações **🔴** destrutivas de banco (ficam numa fila de pendências).
Produção nunca muda antes do seu merge.
