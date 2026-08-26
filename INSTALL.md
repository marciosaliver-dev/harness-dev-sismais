# Instalação manual (sem script)

Se preferir não rodar o instalador, copie à mão. Quase tudo vai para `~/.claude/`
(no Windows: `C:\Users\SEU_USUARIO\.claude\`).

## 1. Copiar os arquivos

| De (neste pacote) | Para |
|---|---|
| `payload/agents/*.md` | `~/.claude/agents/` |
| `payload/commands/*.md` | `~/.claude/commands/` |
| `payload/skills/*/` | `~/.claude/skills/` |
| `payload/config/claude/settings.json` | `~/.claude/settings.json` * |
| `payload/config/opencode/opencode.json` | `~/.config/opencode/opencode.json` * |

\* **Cuidado:** se você já tem esses arquivos, **não sobrescreva**. Abra os dois e traga só o
que quiser. Antes de copiar qualquer coisa, faça um backup de `~/.claude/`.

## 2. Gerar o perfil do projeto

1. Abra `payload/CLAUDE.md.template`.
2. Troque os campos entre `{{ }}`: empresa, produto, stack, gerenciador de pacotes, idioma,
   cores, fontes e os comandos do portão de qualidade (`{{CMD_LINT}}`, `{{CMD_TYPECHECK}}`,
   `{{CMD_TEST}}`).
3. Salve como `~/.claude/CLAUDE.md`.

Ou rode só o assistente:
- Windows: `powershell -ExecutionPolicy Bypass -File .\setup.ps1`
- macOS/Linux: `bash setup.sh`

## 3. Ligar o OpenCode (opcional)

```bash
opencode auth login    # escolha zhipuai-coding-plan, minimax-coding-plan, openrouter…
opencode models        # confere o que ficou disponível
```

Não assina GLM nem MiniMax? Edite `~/.config/opencode/opencode.json` e troque os modelos
pelos que você usa. A estrutura de agentes continua valendo.

## 4. Ligar o Ralph loop (opcional)

O modo `/auto ralph` usa o plugin `ralph-loop`, que **não vem no pacote**. No Claude Code, rode
`/plugin` e instale `ralph-loop`. Sem ele, `/auto` e `/auto-smart` rodam normal — só o modo
`ralph` fica indisponível.

## 5. Testar

Abra o Claude Code e digite `/help`. Os comandos `/fazer`, `/aprovar`, `/prosseguir`,
`/opencode`, `/pr-pronto`, `/fechar-deploy`, `/auto` e `/auto-smart` devem aparecer.

## Desinstalar

Apague de `~/.claude/agents/`, `~/.claude/commands/` e `~/.claude/skills/` os itens deste
pacote (lista no README), ou restaure a pasta em `~/.claude/backups/`.
