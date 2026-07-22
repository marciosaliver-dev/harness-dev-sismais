#!/usr/bin/env bash
# Harness Dev — Instalador (macOS / Linux)
# Uso:  bash install.sh
# Faz backup do que existir, copia agentes/comandos/skills e configura Claude Code + OpenCode.
# Não envia nenhuma chave ou segredo — só configuração.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAYLOAD="$ROOT/payload"
CLAUDE_DIR="$HOME/.claude"
OPEN_DIR="$HOME/.config/opencode"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$CLAUDE_DIR/backups/harness-dev-$STAMP"

echo "== Harness Dev =="
echo "Instalando em: $CLAUDE_DIR"
echo

mkdir -p "$CLAUDE_DIR/agents" "$CLAUDE_DIR/commands" "$CLAUDE_DIR/skills" "$BACKUP"

backup_if_exists() {
  local path="$1"
  if [ -e "$path" ]; then
    local rel="${path#$CLAUDE_DIR/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -R "$path" "$BACKUP/$rel"
  fi
}

echo "-> Copiando agentes de desenvolvimento..."
for f in "$PAYLOAD"/agents/*.md; do
  dst="$CLAUDE_DIR/agents/$(basename "$f")"
  backup_if_exists "$dst"
  cp "$f" "$dst"
done

echo "-> Copiando comandos..."
for f in "$PAYLOAD"/commands/*.md; do
  dst="$CLAUDE_DIR/commands/$(basename "$f")"
  backup_if_exists "$dst"
  cp "$f" "$dst"
done

echo "-> Copiando skills..."
for d in "$PAYLOAD"/skills/*/; do
  name="$(basename "$d")"
  dst="$CLAUDE_DIR/skills/$name"
  backup_if_exists "$dst"
  rm -rf "$dst"
  cp -R "$d" "$dst"
done

# settings.json do Claude Code — conservador: só instala se não existir
if [ -e "$CLAUDE_DIR/settings.json" ]; then
  cp "$PAYLOAD/config/claude/settings.json" "$CLAUDE_DIR/settings.harness-example.json"
  echo "   (já existe settings.json — deixei settings.harness-example.json para comparar)"
else
  cp "$PAYLOAD/config/claude/settings.json" "$CLAUDE_DIR/settings.json"
  echo "   settings.json instalado."
fi

# opencode.json — mesma regra
if command -v opencode >/dev/null 2>&1; then
  mkdir -p "$OPEN_DIR"
  if [ -e "$OPEN_DIR/opencode.json" ]; then
    cp "$PAYLOAD/config/opencode/opencode.json" "$OPEN_DIR/opencode.harness-example.json"
    echo "-> OpenCode: já existe opencode.json — deixei opencode.harness-example.json para comparar."
  else
    cp "$PAYLOAD/config/opencode/opencode.json" "$OPEN_DIR/opencode.json"
    echo "-> OpenCode: opencode.json instalado."
  fi
  echo "   Autentique os provedores com: opencode auth login   (depois confira com: opencode models)"
else
  echo "-> OpenCode não encontrado no PATH — pulei a configuração dele."
  echo "   Quer o roteamento de modelos? Instale em https://opencode.ai e rode este instalador de novo."
fi

echo
echo "Backup do que foi substituído: $BACKUP"

# Perfil do projeto — só na primeira vez
if [ -e "$CLAUDE_DIR/CLAUDE.md" ]; then
  echo
  echo "Perfil já configurado (CLAUDE.md encontrado) — mantido sem alterações."
else
  echo
  bash "$ROOT/setup.sh"
fi

# Ralph loop — plugin opcional (não vem no pacote; ligado pelo próprio Claude Code)
echo
echo "-> Modo /auto ralph (opcional):"
echo "   O loop auto-corretivo usa o plugin 'ralph-loop'. Sem ele, /auto e /auto-smart"
echo "   rodam normal (passada única); só o modo 'ralph' fica indisponível."
echo "   Pra ligar, no Claude Code:  /plugin   (procure e instale 'ralph-loop')."

echo
echo "== Concluído! =="
echo "Abra o Claude Code e digite /help. Comece por /fazer para um plano antes de qualquer mudança."
echo "Fluxo autônomo: /auto (1 gate) ou /auto-smart (modelo forte planeja, rápido executa)."
