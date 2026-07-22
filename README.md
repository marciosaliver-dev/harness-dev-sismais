# Harness Dev — time de IA para desenvolvimento

Pacote pronto para deixar o **Claude Code** com um time de especialistas técnicos, comandos de
fluxo, design system e **roteamento de modelos** — mandando a parte pesada para o **OpenCode**
com Kimi Code ou GLM, que são assinatura de custo fixo.

Sem nenhuma chave ou dado sensível. Só configuração.

## A ideia: cabeça cara, braço barato

O Claude Code planeja, decide e confere. A digitação pesada roda no OpenCode com modelo de
assinatura. Você gasta o modelo mais forte onde ele faz diferença, e o barato onde é volume.

| Tipo de tarefa | Onde roda | Modelo |
|---|---|---|
| Planejar, arquitetura, segurança, migração de risco | **Claude Code** | o mais forte |
| Implementar o grosso, refactor grande, base longa | OpenCode | `kimi-for-coding/k3` |
| Tarefa média do dia a dia | OpenCode | `kimi-for-coding/kimi-for-coding` |
| Volume mecânico, docs, exploração | OpenCode | `kimi-for-coding/...-highspeed` |
| Segunda opinião / review adversarial | OpenCode | `zhipuai-coding-plan/glm-5.2` |
| Plano caiu | OpenCode | `openrouter/moonshotai/kimi-k2.7-code` |

Detalhes e como ligar: [docs/ROTEAMENTO.md](docs/ROTEAMENTO.md).

## O que vem dentro

- **20 agentes técnicos** — backend, frontend, mobile (Android, iOS, multiplataforma),
  desktop, QA, DevOps, FinOps, observabilidade, DBA, segurança, tech lead, code reviewer,
  UX designer, product manager, scrum master, business analyst e tech writer.
- **8 comandos de fluxo:**
  - `/fazer` — refina o pedido e mostra um plano antes de mexer em qualquer coisa
  - `/aprovar` — executa o plano e roda a verificação obrigatória no final
  - `/prosseguir` — decide um detalhe técnico por você, pela melhor prática
  - `/opencode` — manda a execução para o OpenCode e reassume no final
  - `/pr-pronto` — review multiagente do PR até bater os 8 critérios de merge-safety
  - `/fechar-deploy` — merge, deploy e conferência de que tudo realmente subiu
  - `/auto` — do pedido ao PR verde sozinho: planeja em sprints, você aprova uma vez, executa
    até o fim (`/auto+` e `/auto noite` vão direto, sem gate)
  - `/auto-smart` — igual ao `/auto`, mas com modelo fixado por papel: o mais inteligente
    planeja e revisa, o mais recente/rápido executa o grosso
- **Skill `design-system`** — paleta, tipografia, escala de tamanho, espaçamento e regras de
  layout, com `tokens.css` e preset de Tailwind prontos. Vem com as cores de exemplo
  (navy `#10293F`, cyan `#45E5E5`, yellow `#FFB800`, Poppins + Inter) e uma seção clara para
  você trocar pela sua marca.
- **Skill `ux-ui`** — princípios de usabilidade (Nielsen, Krug, "não me faça pensar"), estados
  de tela (vazio/carregando/erro/offline), regras de mobile/PWA e checklist. É o par do
  `design-system`: um cuida do *como o usuário entende*, o outro dos *tokens visuais*.
- **Configuração das duas ferramentas** — `settings.json` do Claude Code (permissões seguras,
  bloqueio de `rm -rf`, push forçado e leitura de `.env`) e `opencode.json` com os agentes
  `build`, `heavy`, `plan`, `explorer`, `reviewer`, `tester`, `docs` e `cc-exec`.
- **Perfil do projeto** — um `CLAUDE.md` gerado por um assistente que pergunta empresa, stack,
  idioma, cores e monta o portão de qualidade e a política de risco do banco.

## Pré-requisitos

- **Claude Code** — <https://docs.claude.com/claude-code>
- **OpenCode** (opcional, para o roteamento) — <https://opencode.ai>

Sem OpenCode o pacote funciona igual; você só perde a parte de rotear execução.

## Instalação em 1 passo

### Windows (PowerShell)
```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

### macOS / Linux
```bash
bash install.sh
```

O instalador faz **backup** do que existir e copia tudo para `~/.claude/`. Na primeira vez ele
roda o assistente de setup. Se você já tem `CLAUDE.md`, `settings.json` ou `opencode.json`, ele
**não sobrescreve** — deixa uma cópia `*.harness-example.*` do lado para comparar.

Prefere na mão? [INSTALL.md](INSTALL.md).

## Como usar

1. Abra o Claude Code na pasta do projeto.
2. Peça a mudança em linguagem natural. O `/fazer` mostra o plano antes de tocar em código.
3. `/aprovar` executa e roda lint, typecheck e teste no final.
4. Tarefa grande e mecânica? `/opencode` manda pro modelo de assinatura.
5. Abriu PR? `/pr-pronto` revisa e corrige até ficar seguro pra merge.

Quer do pedido ao PR verde num comando só? `/auto "o que você quer"` planeja em sprints, mostra
o backlog pra você aprovar **uma vez**, e executa sozinho até o PR verde — sem mergear (produção
é sempre você quem libera). `/auto-smart` faz o mesmo com o modelo mais forte planejando e o mais
rápido executando.

## Ligar o Ralph loop (opcional)

O modo `/auto ralph` e `/auto-smart ralph` roda um **loop auto-corretivo**: em vez de uma passada
única, o Claude re-injeta o mesmo objetivo a cada rodada, vê o próprio trabalho já feito e melhora
em cima, até bater a promessa de conclusão ou o teto de iterações. Isso usa o plugin **`ralph-loop`**,
que **não vem no pacote** — você liga pelo próprio Claude Code:

1. No Claude Code, rode `/plugin`.
2. Procure e instale **`ralph-loop`** (plugin oficial).
3. Pronto: `/auto ralph "..."` passa a ficar disponível.

Sem o plugin, `/auto` e `/auto-smart` rodam normal (passada única); só o modo `ralph` fica
indisponível. O loop **sempre** roda com teto de iterações — automação sem desistência vira loop
infinito, e a promessa de conclusão só sai com evidência real.

## Segurança

- Nenhuma chave, senha, webhook ou caminho pessoal no pacote.
- As permissões já vêm com `rm -rf`, `git push --force` e `git reset --hard` bloqueados, e
  leitura de `.env` e chave privada negada.
- Deploy, merge, apagar dado e qualquer coisa que toque cobrança **nunca** são delegados ao
  modelo barato, e sempre esperam OK humano.
- Tudo que for substituído na instalação vai antes para `~/.claude/backups/`.

## Catálogo de agentes

| Agente | Para quê |
|---|---|
| **backend-developer** | API, regra de negócio, integração, worker |
| **frontend-developer** | tela, componente, estado, acessibilidade |
| **android-developer** · **ios-developer** · **cross-platform-mobile** | app nativo e multiplataforma |
| **desktop-developer** | aplicação desktop |
| **dba** | modelagem, índice, consulta lenta, migração |
| **devops-engineer** | pipeline, container, ambiente, deploy |
| **finops-engineer** | custo de nuvem e de modelo |
| **observability-engineer** | log, métrica, trace, alerta |
| **security-analyst** | ameaça, vulnerabilidade, hardening |
| **qa-engineer** | plano de teste, automação, regressão |
| **code-reviewer** | review de diff com olhar crítico |
| **tech-lead** | decisão técnica, padrão, arquitetura |
| **ux-designer** · **ux-design-expert** | fluxo, usabilidade, interface |
| **product-manager** · **business-analyst** · **scrum-master** | escopo, requisito, ritmo do time |
| **tech-writer** | documentação, README, changelog |

---

Feito para ser simples. Qualquer arquivo em `~/.claude/` pode ser editado à mão depois.
