# Roteamento de modelos — Claude Code + OpenCode

O pacote parte de uma ideia só: **cabeça cara, braço barato**. O Claude Code planeja, decide e
confere. A digitação pesada roda no OpenCode com modelos de assinatura, que têm custo fixo.

## Tabela de decisão

| Tipo de tarefa | Ferramenta | Modelo |
|---|---|---|
| Planejar, arquitetura, escolher biblioteca | Claude Code | o mais forte da sessão |
| Review de segurança, dado sensível, cobrança | Claude Code | nunca sai daqui |
| Migração 🔴 de banco, deploy, merge | Claude Code | com aprovação humana |
| Implementar o grosso, refactor grande, base longa | OpenCode | `zhipuai-coding-plan/glm-5.3` |
| Tarefa média do dia a dia | OpenCode | `zhipuai-coding-plan/glm-5.2` |
| Volume mecânico, renomear em massa, docs | OpenCode | `zhipuai-coding-plan/glm-4.7` |
| Segunda opinião / review adversarial | OpenCode | `minimax-coding-plan/MiniMax-M3` |
| Plano caiu, modelo fora do ar | OpenCode | `minimax-coding-plan/MiniMax-M3` |

**Assinatura primeiro.** GLM e MiniMax são custo fixo — pode rodar à vontade. Pagamento por
token (OpenRouter) é rede de segurança, não padrão.

**Quem aplica isso sozinho.** O `/auto-smart` já usa esta tabela por baixo: o modelo mais forte
planeja e revisa, o mais recente/rápido executa o grosso, e o volume mecânico ou a segunda
opinião vão pro braço barato (OpenCode/GLM). Segurança e review nunca descem de modelo. O `/auto`
faz o mesmo fluxo, mas herdando o modelo da sessão em vez de fixar por papel.

**Segunda cabeça de outro fornecedor.** O review adversarial roda em MiniMax de propósito,
justamente porque o resto roda em GLM: modelo diferente erra diferente, e o que um deixa passar
o outro pega. Se você trocar o primário, troque o reviewer junto, senão a segunda cabeça vira a
mesma cabeça.

## Por que GLM

A assinatura do GLM Coding Plan (`zhipuai-coding-plan`) entrega uma família inteira pelo mesmo
preço fixo, e é isso que deixa rodar à vontade:

| Modelo | Para quê |
|---|---|
| `zhipuai-coding-plan/glm-5.3` | o mais forte — refactor grande, base longa, tarefa difícil, review |
| `zhipuai-coding-plan/glm-5.2` | o cavalo de batalha do dia a dia. É o único com 1M de contexto confirmado |
| `zhipuai-coding-plan/glm-4.7` | rápido e leve — volume mecânico, leitura, docs |

⚠️ **No plano Max a escada tem dois degraus, não três.** Pedido de `glm-5.2` é redirecionado
pro `glm-5.3` dentro do plano, então carimbar `5.2` esperando gastar menos é ilusão. Sobram
`glm-5.3` e `glm-4.7` de verdade. Nos planos Lite e Pro os três valem.

**E o MiniMax.** Entra como segunda assinatura (`minimax-coding-plan/MiniMax-M3`): 1M de
contexto e quota que **não** divide com o GLM, então um não derruba o outro. Ele não tem
família de degraus, é um modelo só que serve do crítico ao mecânico. Aqui ele faz o review
adversarial e é a rede quando o GLM estoura a janela.

## Como ligar

1. Instale o OpenCode: <https://opencode.ai>
2. Autentique os provedores que você assina:
   ```bash
   opencode auth login      # escolha zhipuai-coding-plan, minimax-coding-plan, openrouter…
   opencode models          # confere o que ficou disponível
   ```
3. O instalador deste pacote coloca o `opencode.json` em `~/.config/opencode/`. Se você já tem
   um, ele **não sobrescreve** — deixa como `opencode.harness-example.json` pra você comparar.
4. Não assina GLM nem MiniMax? Troque os modelos no `opencode.json` pelos que você usa. A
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
