---
name: auto
description: Use quando quiser que UM comando leve um pedido do texto ao PR verde, de forma autônoma. `/auto` tem 1 gate de aprovação; `/auto+` e `/auto noite` rodam sem gate; `/auto opencode` executa no OpenCode; `/auto ralph` liga o loop auto-corretivo. Triggers — "/auto", "faça isso sozinho até o fim", "modo autônomo", "roda a noite toda", "do pedido ao PR sozinho". NÃO usar para mudança pontual já clara (use /fazer) nem para dúvida conceitual.
---

# /auto — do pedido ao PR verde, sozinho

Você fala o que quer, o Claude monta o plano completo, gera sprints e tarefas, e executa
sozinho até um **PR verde pronto pra merge** — com **1 gate só** (aprovar o backlog) e depois
mãos fora.

**Maestro, não reimplementa.** Cada etapa chama o que já existe no pacote: `/fazer` (refino do
pedido), `/aprovar` (execução + verificação), `/prosseguir` (decidir detalhe técnico),
`/pr-pronto` (review multiagente), `/fechar-deploy` (merge + deploy), `roteador-opencode`
(execução barata), `design-system` e `ux-ui` (telas). O mapa de especialista por tarefa fica em
[`../_shared/expert-map.md`](../_shared/expert-map.md) — não duplique.

```
PLANEJAR (autônomo) → [ÚNICO GATE: /aprovar o backlog] → EXECUTAR sprint a sprint (mãos fora)
   → FECHO: criar/atualizar PR → review adversarial → teste navegando → PR verde → resumo
                                          ⊗ só para em: 🔴 banco | merge/deploy | bloqueio real
```

## Modos

| Comando | O que faz |
|---|---|
| `/auto <pedido>` | Fluxo completo **com 1 gate**: planeja → mostra o backlog e **PARA** → executa até PR verde. |
| `/auto+ <pedido>` | **Sem gate** — planeja e executa direto. Só para em ambiguidade que muda a direção ou ação 🔴. |
| `/auto noite <pedido>` | Contínuo, sem gate. O que precisa de OK (🔴) vai pra fila de pendências em vez de travar. |
| `/auto opencode <pedido>` | Planeja no Claude, executa no OpenCode (skill `roteador-opencode`). O Claude supervisiona e reassume pro PR verde. |
| `/auto ralph <pedido>` | Liga o **loop auto-corretivo** por cima do fluxo (plugin `ralph-loop`, opcional — ver *"Modo Ralph"*). |
| `/auto status` | Placar de sprints/tarefas lendo o state. Não executa. |
| `/auto retomar` | Continua de onde parou. |
| `/auto pausar` | Para após a tarefa atual; estado preservado. |

## Modelo de execução

**Padrão: cada agente herda o modelo da sessão** — respeita o modelo que você escolheu, sem
forçar nada. Único ajuste: **downgrade opcional pro modelo barato** em lote claramente mecânico
(boilerplate, rename em massa, docs, lint-fix), sobretudo no `noite`. Review e segurança **nunca**
levam downgrade. Quer fixar o modelo por papel (mais forte planeja, mais rápido executa)? Use
`/auto-smart`.

## Multiagente é o padrão

Distribuir entre agentes especializados em paralelo é o default, não exceção: ≥2 tarefas
independentes → um agente por tarefa; review → revisores adversariais em paralelo, cada um
tentando refutar. Trivial num arquivo só → 1 agente. **Paralelismo seguro:** duas tarefas que
escrevem no mesmo arquivo não rodam juntas — serialize ou isole em worktree. Migração e ação 🔴
nunca paralelizam.

## Estado — `.claude/auto-state.json`

Grave na raiz do projeto ao planejar e atualize a cada tarefa. Guarde: `topic`, `size` (S/M/L/XL),
`mode`, `engine` (claude/opencode), `status` (planning/awaiting_approval/executing/blocked/done),
caminhos do PRD/SPEC, `squad[]`, `branch`, `pr_url`, `current`, `parked[]` (o que espera seu OK),
e as `sprints[]` com `tasks[]` (cada tarefa com `desc`, `accept`, `files`, `agent`, `expert_skill`
do mapa, `touches_ui`, `status`, `verify`, `usability`). Pegue data/hora real do sistema. Garanta
`.claude/` no `.gitignore` — o state é local, não commita.

## FASE A — PLANEJAR (roda direto até o gate)

Cadeia de artefatos: **PRD → SPEC → Sprints → Tarefas** (para S/M, condense num só doc).

1. **Refinar + right-size.** Detecte tipo (feature/fix/refactor/migração) e escopo. Leia
   `CLAUDE.md`/`AGENTS.md` da raiz e aplique invariantes, paleta e política de risco de banco.
   **Leia os scripts reais do `package.json`** (lint/typecheck/test/build) — não invente comando.
   Faça as perguntas mínimas, agrupadas e em linguagem simples, só quando a resposta mudar o
   resultado.
2. **PRD** — o "porquê" e o "quê", em linguagem de produto, sem jargão.
3. **SPEC técnica** — convoque o squad em paralelo (explorar o que reusar, levantar 2–3
   abordagens com trade-offs, comparar com como as melhores empresas fariam). Consolide numa
   abordagem única (arquitetura, dados, contratos, riscos, plano de teste).
4. **Dimensionar o squad.** Cheque se os agentes do pacote cobrem as especialidades do backlog.
   Faltou uma? **Crie um subagente** em `.claude/agents/<nome>.md` (é aditivo e seguro). Tem
   tarefa de UI? Crie o `wcag-auditor` e use no fan-out de telas.
5. **Decompor em sprints e tarefas.** Cada tarefa com `accept` verificável, `files`, `agent`
   responsável e a `expert_skill` do [mapa](../_shared/expert-map.md). Ordene por dependência e
   marque o que roda em paralelo. Tarefas que tocam 🔴 banco ou deploy = paradas obrigatórias.
6. **Gravar o state** → `status: awaiting_approval`.

## FASE B — GATE (só no `/auto`; pulado no `+`/`noite`)

Apresente o backlog enxuto, em PT-BR e linguagem de produto: o que entendeu + tamanho, links do
PRD/SPEC, squad, o backlog (sprints/tarefas com aceite, agente, `expert_skill`, o que roda em
paralelo), o fecho-padrão que sempre roda no fim, e os riscos + onde vai parar obrigatoriamente
(🔴). Termine com *"Digite **/aprovar** para eu executar tudo sozinho até o PR verde"* e **PARE**.

No `+`/`noite`, mostre o backlog só como aviso e **siga direto**. Exceção: ambiguidade que muda a
direção do trabalho → faça **1** pergunta antes.

## FASE C — EXECUTAR (mãos fora, multiagente)

Crie a branch (`feat/<topic>`) → `status: executing`. Por sprint:

1. **Agrupe por dependência.** Independentes → em paralelo (um agente cada, numa única mensagem).
2. **Implementar.** Cada agente **carrega a `expert_skill` da tarefa antes de codar** e aplica a
   boa prática do domínio. Modelo herda a sessão (barato só no lote mecânico marcado).
3. **Quality gate por tarefa.** Rode os comandos reais do projeto (lint + typecheck + test +
   build) e auto-corrija em loop até verde (máx ~3 rodadas). Nunca entregue vermelho.
4. **Review adversarial em paralelo.** Para cada tarefa concluída, dispare revisores
   independentes (bugs, erros silenciosos, segurança se tocar dado sensível, tipos). Cada um
   tenta refutar. Consolide os achados.
5. **Correções em loop** até convergir (0 achados de alta severidade por 2 rodadas, ou máx 3).
6. **Teste de usabilidade (tarefas de UI).** Suba o app e navegue os fluxos alterados como uma
   criança de 10 anos: caminho feliz + 1 erro, tire screenshots, cheque o console. Rode o
   `wcag-auditor` em paralelo. Problema → volta pro loop. Sem UI → marque `usability: N/A`.
7. **Commit atômico** por tarefa (1 commit, mensagem no padrão do projeto, em inglês). Não mergeia.
8. **Barreira de sprint.** Só feche a sprint com todas as tarefas verdes, revisadas, testadas e
   commitadas. Atualize o state e avance sozinho.

**Banco/deploy:** escreva a migração como **arquivo versionado**; aplique 🟢/🟡 **num preview
isolado** (nunca produção); enfileire 🔴 em `parked[]`. A produção só muda no seu merge.

## Fecho-padrão (sempre roda até o PR verde)

Com todas as sprints prontas: quality gate final sobre o diff → review final consolidado em
paralelo → teste de usabilidade ponta a ponta (se houve UI) → **push + abrir/atualizar o PR**
(corpo com links do PRD/SPEC e screenshots) → confirmar o **PR verde** (CI passando). Sem merge.

## FASE D — ENCERRAR

Resumo em linguagem de produto, com evidência real: sprints/tarefas/commits, verificação
(lint/type/test/build), review adversarial (0 alta severidade), usabilidade (telas navegadas ou
N/A), o link do PR verde e as pendências pro seu OK (fila `parked`). Feche com até 5 melhorias
óbvias que ficaram visíveis. Próximo passo: **dar merge** (o CI aplica na produção) ou rodar
`/fechar-deploy`.

## Modo Ralph (opcional) — loop auto-corretivo até o deploy

`/auto ralph` liga o **Ralph Loop** por cima do fluxo: em vez de uma passada única, o mesmo
prompt é re-injetado a cada tentativa de encerrar a sessão (via stop hook), e a cada rodada o
Claude vê o próprio trabalho já gravado no state/arquivos/git e melhora em cima, até bater a
promessa terminal ou o teto de segurança. Ao secar o backlog, dispara `/pr-pronto` (até o PR
ficar mergeável) e depois `/fechar-deploy` (até finalizar), só então emite
`<promise>DEPLOY FINALIZADO</promise>`.

- **Requer o plugin `ralph-loop`** (opcional, não vem no pacote). Ligue com o marketplace de
  plugins do Claude Code — ver o README, seção "Ligar o Ralph loop". Sem o plugin, `/auto` roda
  normal (passada única); só o modo `ralph` fica indisponível.
- **Ligar:** após a FASE A (e o gate), grave o bloco `ralph` no state e inicie com
  `/ralph-loop "<prompt de continuação lendo o auto-state>" --completion-promise "DEPLOY FINALIZADO" --max-iterations 15`.
- **Anti loop-infinito (obrigatório):** `--max-iterations` sempre presente; a promessa só sai
  com evidência real; 🔴 banco / tarefa travada sem caminho / 2 rodadas sem mudança / teto param
  o loop **sem** emitir a promessa e reportam em linguagem simples. `/cancel-ralph` é o freio
  manual. Automação sem desistência vira loop infinito — o Ralph nunca re-tenta pra sempre.

## Ferramental opcional (melhora se instalado)

O `/auto` roda com os agentes e skills deste pacote. Se você tiver plugins extras instalados no
Claude Code (painéis de review dedicados, agentes de exploração/planejamento, o plugin
`ralph-loop`), o fluxo os aproveita automaticamente. Nada disso é obrigatório.

## Guardrails invioláveis (mesmo em mãos-fora)

- **🔴 banco** (apagar tabela/coluna com dado, limpar tabela, afrouxar acesso, mexer em
  auth/cobrança) → **nunca autônomo**. Modo normal: para e pede OK com SQL + impacto + rollback.
  Modo contínuo: enfileira em `parked[]` e segue com o resto.
- **🟢/🟡 banco** → autônomo **no preview** (🟡 mostra o SQL no log). Migração sempre como arquivo
  versionado; produção só via CI no merge.
- **Merge na branch principal** → **sempre seu**. O `/auto` deixa o PR verde, mas não mergeia.
- **Travou numa decisão técnica?** → resolva pela melhor prática (lógica do `/prosseguir`;
  pesquise se estiver inseguro). Só vire `blocked` se for 🔴 e ainda inseguro.
- **Não duplicar** lógica das skills — sempre invocá-las via a tool `Skill`.
- **Atualizar o state** a cada tarefa (audit trail + retomável). Nunca declarar pronto sem
  evidência. Sempre PT-BR; código em inglês.

## Quando NÃO usar
- Mudança pontual já clara → `/fazer`.
- Só publicar algo pronto → `/fechar-deploy`.
- Dúvida conceitual / pedido de explicação → responder normal.
