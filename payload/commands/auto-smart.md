---
description: Modelo mais inteligente planeja, modelo mais recente executa — mesmo fluxo do /auto (texto → PR verde), mas com modelo fixado por papel. /auto-smart tem 1 gate; +/noite vão direto
---

Use a skill `auto-smart`.

Argumento: $ARGUMENTS — descrição livre do que você quer, ou um subcomando: `+ <pedido>`
(sem gate), `noite <pedido>` (contínuo), `opencode <pedido>` (execução no OpenCode),
`ralph <pedido>` (loop auto-corretivo), `status`, `retomar`, `pausar`.

**A ideia:** separar quem **pensa** de quem **executa**.
- 🧠 **Estrategista = o modelo mais inteligente** — pensa, refina, arquiteta e decompõe
  (PRD → SPEC → Sprints → Tarefas) e **decide qual modelo executa cada tarefa**. Também faz
  **review adversarial + segurança**.
- 🟦 **Executor = o modelo mais recente/rápido** faz o grosso da implementação · 🟪 o
  estrategista pega só as tarefas críticas.

É o **`/auto` com roteamento de modelo FIXO** (o `/auto` herda a sessão; aqui a gente força de
propósito). Todo o resto é idêntico: squad dinâmico, multiagente em paralelo, quality gate +
review adversarial + teste de usabilidade navegando, guardrails invioláveis (🔴 para; **nunca
merge na branch principal**; preview-first).

**Variantes:**
- `/auto-smart <pedido>` → estrategista planeja, **mostra o backlog (com o executor de cada
  tarefa) e PARA** aguardando `/aprovar`, depois o executor roda.
- `/auto-smart+ <pedido>` → sem gate: planeja e executa direto. Só para em ambiguidade ou 🔴.
- `/auto-smart noite <pedido>` → contínuo, sem gate, enfileira 🔴.
- `/auto-smart opencode <pedido>` → estrategista planeja no Claude, execução no OpenCode
  (ver skill `roteador-opencode`).

Se vazio, pergunte: **"O que você quer que eu construa de ponta a ponta? O modelo mais forte
monta o plano em sprints, mostra pra você aprovar uma vez, e o executor toca sozinho até o PR
verde."**

Fluxo: **PLANEJAR** (estrategista, carimba o executor de cada tarefa no state) → **GATE** (só
no `/auto-smart`) → **EXECUTAR** (cada tarefa no modelo carimbado; review + segurança sempre no
mais forte; fallback executor→forte após 2 falhas; commit por tarefa; PR verde sem merge) →
**ENCERRAR** (PR verde + recorte de acerto por modelo + resumo + pendências).

**O que é autônomo:** estrategista planejar/revisar; executor codar, testar, corrigir,
commitar/push/abrir PR, e aplicar migrações 🟢/🟡 em preview. **O que SÓ você faz:** dar
**merge** e aprovar ações **🔴** de banco.
