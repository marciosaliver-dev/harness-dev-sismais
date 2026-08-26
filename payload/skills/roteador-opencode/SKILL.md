---
name: roteador-opencode
description: Use quando a tarefa de código puder ser executada fora do Claude Code para economizar — manda a implementação para o OpenCode rodando GLM ou MiniMax, com o Claude planejando e conferindo. Triggers — "/opencode", "roda no opencode", "manda pro glm", "executa com GLM", "economiza modelo nisso", "usa a assinatura", "roda isso mais barato". NÃO usar para decisão de arquitetura, review de segurança ou qualquer coisa irreversível — isso fica no Claude.
---

# Roteador OpenCode — o Claude pensa, o OpenCode executa

A ideia é simples: **cabeça cara, braço barato**. O Claude Code planeja, decide e confere.
A digitação pesada roda no OpenCode com modelos de assinatura (custo fixo, pode usar à vontade).

## Quando rotear

| Tipo de tarefa | Onde roda | Modelo |
|---|---|---|
| Planejar, decidir arquitetura, escolher biblioteca | **Claude Code** | modelo mais forte da sessão |
| Review de segurança, dado sensível, cobrança, migração 🔴 | **Claude Code** | nunca sai daqui |
| Implementar o grosso, refactor grande, base longa | OpenCode | `zhipuai-coding-plan/glm-5.3` |
| Tarefa média do dia a dia (tela, endpoint, ajuste) | OpenCode | `zhipuai-coding-plan/glm-5.2` |
| Volume mecânico, renomear em massa, docs, exploração | OpenCode | `zhipuai-coding-plan/glm-4.7` |
| Segunda opinião / review adversarial | OpenCode | `minimax-coding-plan/MiniMax-M3` (outro fornecedor, de propósito) |
| Plano caiu ou modelo não responde | OpenCode | `minimax-coding-plan/MiniMax-M3` |

Regra de bolso: **assinatura primeiro** (GLM e MiniMax são custo fixo), pagamento por token
só como rede de segurança. Se a tarefa é difícil de reverter, ela **não** sai do Claude.

## Passo a passo

### 1. Confirmar que dá pra rotear
Rode `opencode models` e confira que o provedor está autenticado. Se o binário não existir ou
o login estiver vencido, **avise em uma linha e execute no Claude mesmo** — nunca deixe a
tarefa parada em silêncio.

### 2. Planejar no Claude
Monte o plano completo antes de delegar: arquivos que serão tocados, critério de aceite por
tarefa, dependências entre elas e o comando do portão de qualidade. Sem plano bom, o modelo
barato erra caro.

### 3. Escrever o handoff
Grave `.claude/handoff-opencode.md` na raiz do projeto, autocontido (o OpenCode não vê a
conversa). Estrutura:

```markdown
# Handoff — <título da tarefa>

## Contexto
<o que é o projeto, stack, onde mexer, em 5 linhas>

## Portão de qualidade (rodar até ficar verde)
<comandos de lint, typecheck e teste>

## Guardrails (não negociáveis)
- Nunca commitar .env, chave ou token
- Nunca fazer merge na branch principal
- Nenhuma ação 🔴 de banco (apagar tabela/coluna, abrir acesso, mexer em autenticação)
- 1 commit por tarefa, mensagem em inglês no padrão feat/fix
- Mexer só nos arquivos listados

## Backlog
### T1 — <título>
- **Arquivos:** ...
- **Aceite:** ...
- **Esforço:** mecânico | médio | difícil
- **Depende de:** —
```

### 4. Delegar
```bash
# tarefa média (padrão da assinatura)
opencode run "Leia .claude/handoff-opencode.md e execute o backlog tarefa a tarefa: implementar, rodar o portao de qualidade ate verde, commitar cada tarefa. Respeite os guardrails."

# tarefa pesada / base longa
opencode run --model zhipuai-coding-plan/glm-5.3 "<mesmo prompt>"

# volume mecânico
opencode run --model zhipuai-coding-plan/glm-4.7 "<mesmo prompt>"

# segunda opinião antes de fechar (outro fornecedor, de propósito)
opencode run --model minimax-coding-plan/MiniMax-M3 "Revise o diff da branch atual: bugs, seguranca e boas praticas. Nao edite nada, so aponte."
```

### 5. Reassumir no Claude
Terminada a execução:
- Leia o diff inteiro (`git diff`), não confie no relatório do executor.
- Rode o portão de qualidade você mesmo.
- Confira se ele saiu do escopo (arquivo tocado que não estava no handoff → reverter).
- Review final e, se tiver PR, siga para `/pr-pronto`.

## Regras invioláveis
- **Nunca** delegue ação irreversível: apagar dado, deploy em produção, merge, mexer em cobrança.
- **Nunca** aceite o "está pronto" do executor sem rodar a verificação por conta própria.
- **Nunca** exponha chave no prompt do handoff — o arquivo pode acabar commitado.
- Se o executor tentar algo proibido, **interrompa** e traga a tarefa de volta pro Claude.
