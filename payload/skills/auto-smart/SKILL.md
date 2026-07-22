---
name: auto-smart
description: Use quando quiser o mesmo fluxo autônomo do /auto (texto → PR verde), mas com ROTEAMENTO DE MODELO FIXO — o modelo mais inteligente é o estrategista que pensa e monta o plano, e o modelo mais recente/rápido é o executor das tarefas (o forte fica no crítico + review/segurança). Variantes — `/auto-smart` (1 gate), `/auto-smart+` e `/auto-smart noite` (sem gate), `/auto-smart opencode`, `/auto-smart ralph`, `status`, `retomar`, `pausar`. Triggers — "/auto-smart", "o forte planeja e o rápido executa", "planeja com o melhor executa com o mais rápido". NÃO usar quando quiser o comportamento padrão de herdar a sessão (use /auto).
---

# /auto-smart — o mais inteligente planeja, o mais recente executa

`/auto-smart` é o **`/auto` com uma única diferença deliberada: o modelo de cada papel é
FIXADO, não herdado da sessão.**

- 🧠 **Estrategista = o modelo mais inteligente.** Pensa, refina, arquiteta e decompõe (PRD →
  SPEC → Sprints → Tarefas), dimensiona o squad e **decide qual executor pega cada tarefa**
  (carimba o `model`). Também faz **review adversarial + segurança**.
- 🟦 **Executor = o modelo mais recente/rápido.** Implementa, testa, corrige e entrega o grosso —
  rápido e barato no volume. 🟪 O estrategista pega só as tarefas críticas.

**Tudo o mais é idêntico ao `/auto`** — e esta skill **delega** a ele: mesma cadeia de
artefatos, squad dinâmico, multiagente em paralelo, `expert_skill` obrigatória por tarefa
([mapa](../_shared/expert-map.md)), quality gate + review adversarial + teste de usabilidade
navegando, estado retomável, guardrails invioláveis (🔴 para; **nunca merge na branch
principal**; preview-first). **Leia a skill `auto` como base** — aqui documento só o delta de
roteamento de modelo.

> **Dois carimbos por tarefa, não um.** O estrategista carimba cada tarefa com `model` (quem
> executa) **e** `expert_skill` (qual manual carrega). São independentes: o executor rodando uma
> tela carrega `ux-ui`/`design-system`; rodando uma migração carrega o especialista de banco. O
> modelo diz *quão forte* é o executor; a `expert_skill` diz *com qual manual* ele trabalha.

```
ESTRATÉGA PLANEJA → [GATE: /aprovar o backlog] → EXECUTOR RODA (mãos fora)
   → FECHO: PR → review adversarial (forte) → teste navegando → PR verde
                              ⊗ só para em: 🔴 banco | merge/deploy | bloqueio real
```

## Modos

| Comando | O que faz |
|---|---|
| `/auto-smart <pedido>` | **Com 1 gate.** Estrategista planeja → mostra o backlog (com o executor de cada tarefa) e **PARA** pro `/aprovar` → executor roda até PR verde. |
| `/auto-smart+ <pedido>` | **Sem gate** — planeja e executa direto. Só para em ambiguidade que muda a direção ou ação 🔴. |
| `/auto-smart noite <pedido>` | Contínuo, sem gate, enfileira 🔴 em pendências. |
| `/auto-smart opencode <pedido>` | Estrategista planeja no Claude, execução no OpenCode (skill `roteador-opencode`). O Claude supervisiona e reassume pro review final + PR verde. |
| `/auto-smart ralph <pedido>` | Modo Ralph (opcional) — loop auto-corretivo por todo o backlog + cadeia de fecho. Ver *"Modo Ralph"* na skill `auto`. |
| `/auto-smart status` | Placar + **estimativa de custo por modelo**. Não executa. |
| `/auto-smart retomar` · `pausar` | Continua / para após a tarefa atual. |

## Roteamento de modelo — o coração do /auto-smart

Ao decompor, o estrategista **carimba cada tarefa** com um executor, seguindo a tabela (que fica
no state em `routing` e é configurável sem editar a skill):

| Perfil da tarefa | Executor | Por quê |
|---|---|---|
| **Volume / padrão** (CRUD, componente comum, wiring, ajuste de tela previsível) | **o mais recente/rápido** (`model: 'sonnet'`) | rápido e barato no grosso |
| **Complexo / crítico** (arquitetura, lógica delicada, migração/acesso sensível, concorrência, algoritmo) | **o mais forte** (`model: 'opus'`) | onde errar é caro |
| **Review adversarial + segurança** (sempre) | **o mais forte** (`model: 'opus'`) | a parte que pega bug nunca leva downgrade |
| **Lote mecânico** (rename, boilerplate, docs, lint-fix) — opcional | **o barato** (`model: 'haiku'`) | corta custo/tempo sem risco |

Regras invioláveis do roteamento:
- **O estrategista decide, mas o padrão vive no state** (`routing`) — dá pra sobrescrever sem
  editar a skill. Ex.: `/aprovar com ajuste: o forte faz tudo, o rápido só docs`.
- **Review e segurança = o mais forte, sempre.** Nunca descem.
- **Como aplicar:** `model: 'sonnet' | 'opus' | 'haiku'` no `Agent`/`Task`, ou `opts.model` no
  `Workflow`. O planejador roda no mais forte. Ajuste os nomes de modelo ao seu ambiente.
- **O forte não implementa o grosso.** Ele planeja, roteia e revisa; quem escreve o volume é o
  executor rápido (exceção: tarefas carimbadas críticas).

## Estado — acréscimos ao schema do /auto

```json
{
  "strategist": "opus",
  "routing": { "bulk": "sonnet", "complex": "opus", "review": "opus", "security": "opus", "mechanical": "haiku" },
  "cost_hint": { "opus": 5, "sonnet": 1, "haiku": 0.2 }
}
```

Cada tarefa ganha, além do schema do `/auto`: `model` (obrigatório aqui, carimbado pelo
estrategista) e `attempts: 0` (contador do fallback). `model` e `expert_skill` são independentes.

### Fallback de executor (rápido → forte)

Para cada tarefa marcada com o executor rápido: roda + quality gate + review. Se falhar **2
vezes** (`attempts >= 2`), **promove automaticamente pro modelo forte**, registra em `notes` e
roda de novo. Tarefa já no forte que falhe 2x vira `blocked` + `parked` (evita loop). Review e
segurança nunca são promovidos "pra baixo".

### `/auto-smart status` com custo por modelo

Some as tarefas por `model` e mostre o custo relativo (pesos de `cost_hint`), a economia estimada
pelo roteamento e as promoções. Nunca execute nada neste modo.

```
🧠 AUTO-SMART — <topic>            [executando]
Estrategista: mais forte · Executor: mais recente
Sprint 1 ✅   Sprint 2 ▶️   Sprint 3 ⬜
   S2.T1 ✅ 🟦   S2.T2 ✅ 🟪   S2.T3 ▶️ 🟦   S2.T4 ⬜ 🟪
Distribuição: 🟪 forte 4 · 🟦 rápido 7 · ⬛ barato 2   → economia ~58% vs tudo no forte
```

### Métrica de acerto por modelo (no fecho)

Registre quantas tarefas cada modelo entregou verde de primeira (sem fallback/rework), junto do
recorte por especialista. Cruzar os dois mostra se um problema é do *modelo* ou do *manual*. Se
não der pra gravar, ponha em `notes` e siga — nunca trave o fecho pela métrica.

## Fases

- **A — PLANEJAR** (estrategista, `model: 'opus'`): toda a FASE A do `/auto`, carimbando `model`
  e `expert_skill` por tarefa + `strategist`/`routing`/`cost_hint`/`attempts`. Antes de analisar
  código numa branch que já existe, cheque a sanidade do repo (quão atrás da base, se o commit
  local já foi mergeado) — árvore velha gera diagnóstico falso.
- **B — GATE** (só no `/auto-smart`): backlog igual ao `/auto` + linha de papéis (estrategista/
  executor/review) + selo 🟦/🟪/⬛ e a `expert_skill` de cada tarefa. Termine com *"Digite
  **/aprovar** para liberar o executor"* e **PARE**. No `+`/`noite`, aviso e segue direto.
- **C — EXECUTAR**: igual ao `/auto`, com o roteamento fixo — cada tarefa no `model` carimbado
  (nunca herdando a sessão) e carregando a `expert_skill`. Review e segurança sempre no forte, em
  paralelo. Aplique o fallback. Paralelismo seguro e preview-first como no `/auto`.
- **D — FECHAR**: PR verde, revisado (forte), testado navegando, sem merge. Registre o recorte
  por modelo. Resumo em linguagem de produto + pendências.

## Modo Ralph (opcional)

Igual ao `/auto ralph` — liga o plugin `ralph-loop` por cima do fluxo, cobrindo todo o backlog +
a cadeia `/pr-pronto` → `/fechar-deploy` até `<promise>DEPLOY FINALIZADO</promise>`. **Requer o
plugin `ralph-loop`** (opcional, ver README). Delta do `/auto-smart`: as rodadas seguem o
roteamento fixo (executor roda, forte revisa). Anti loop-infinito obrigatório: `--max-iterations`
sempre presente; para sem emitir a promessa em 🔴 / travado / 2 rodadas sem mudança / teto.

## Guardrails invioláveis (herdados do /auto)

- Nunca merge na branch principal (produção muda só no seu merge → CI aplica).
- 🔴 banco para e pede OK; no modo sem gate, vira fila de `parked`.
- Preview-first: migração 🟢/🟡 em preview, nunca produção. Estado em `.claude/auto-state.json`.
- PT-BR sempre, linguagem simples; decisão puramente técnica → melhor prática (lógica do
  `/prosseguir`).

## Quando NÃO usar
- Quer o comportamento padrão (herdar a sessão) → **`/auto`**.
- Mudança pontual já clara → `/fazer`.
- Só publicar algo pronto → `/fechar-deploy`.
