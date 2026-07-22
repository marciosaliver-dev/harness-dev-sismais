# Roteamento de modelos — Claude Code + OpenCode

O pacote parte de uma ideia só: **cabeça cara, braço barato**. O Claude Code planeja, decide e
confere. A digitação pesada roda no OpenCode com modelos de assinatura, que têm custo fixo.

## Tabela de decisão

| Tipo de tarefa | Ferramenta | Modelo |
|---|---|---|
| Planejar, arquitetura, escolher biblioteca | Claude Code | o mais forte da sessão |
| Review de segurança, dado sensível, cobrança | Claude Code | nunca sai daqui |
| Migração 🔴 de banco, deploy, merge | Claude Code | com aprovação humana |
| Implementar o grosso, refactor grande, base longa | OpenCode | `kimi-for-coding/k3` |
| Tarefa média do dia a dia | OpenCode | `kimi-for-coding/kimi-for-coding` |
| Volume mecânico, renomear em massa, docs | OpenCode | `kimi-for-coding/kimi-for-coding-highspeed` |
| Segunda opinião / review adversarial | OpenCode | `zhipuai-coding-plan/glm-5.2` |
| Plano caiu, modelo fora do ar | OpenCode | `openrouter/moonshotai/kimi-k2.7-code` |

**Assinatura primeiro.** Kimi Code e GLM são custo fixo — pode rodar à vontade. Pagamento por
token (OpenRouter) é rede de segurança, não padrão.

**Quem aplica isso sozinho.** O `/auto-smart` já usa esta tabela por baixo: o modelo mais forte
planeja e revisa, o mais recente/rápido executa o grosso, e o volume mecânico ou a segunda
opinião vão pro braço barato (OpenCode/GLM). Segurança e review nunca descem de modelo. O `/auto`
faz o mesmo fluxo, mas herdando o modelo da sessão em vez de fixar por papel.

**Segunda cabeça de outro fornecedor.** O review adversarial roda em GLM de propósito: modelo
diferente erra diferente, e o que um deixa passar o outro pega.

## Por que Kimi Code

A assinatura do Kimi Code (`kimi-for-coding`) entrega três modelos pelo mesmo preço fixo:

| Modelo | Para quê |
|---|---|
| `kimi-for-coding/k3` | o mais forte — refactor grande, base longa, tarefa difícil |
| `kimi-for-coding/kimi-for-coding` | o cavalo de batalha do dia a dia |
| `kimi-for-coding/kimi-for-coding-highspeed` | rápido e barato — volume mecânico, leitura, docs |

## Como ligar

1. Instale o OpenCode: <https://opencode.ai>
2. Autentique os provedores que você assina:
   ```bash
   opencode auth login      # escolha kimi-for-coding, zhipuai-coding-plan, openrouter…
   opencode models          # confere o que ficou disponível
   ```
3. O instalador deste pacote coloca o `opencode.json` em `~/.config/opencode/`. Se você já tem
   um, ele **não sobrescreve** — deixa como `opencode.harness-example.json` pra você comparar.
4. Não assina Kimi nem GLM? Troque os modelos no `opencode.json` pelos que você usa. A
   estrutura de agentes (`build`, `heavy`, `plan`, `explorer`, `reviewer`, `tester`, `docs`,
   `cc-exec`) continua valendo.

## Como o handoff funciona

O Claude Code escreve `.claude/handoff-opencode.md` — um documento autocontido, porque o
OpenCode não enxerga a conversa. Dentro vai: contexto do projeto, portão de qualidade,
guardrails e o backlog tarefa a tarefa com critério de aceite.

```bash
opencode run "Leia .claude/handoff-opencode.md e execute o backlog tarefa a tarefa: implementar, rodar o portao de qualidade ate verde, commitar cada tarefa. Respeite os guardrails."
```

Depois o Claude reassume: lê o diff, roda a verificação por conta própria e faz o review final.
Nunca aceite o "está pronto" do executor sem conferir.

## O que nunca é delegado

- Deploy em produção
- Merge na branch principal
- Apagar dado, limpar tabela, abrir acesso no banco
- Qualquer coisa que toque cobrança
- Leitura ou manuseio de chave e segredo
