#!/usr/bin/env bash
# Assistente de setup — gera o CLAUDE.md do seu projeto (macOS / Linux)
# Pode rodar sozinho:  bash setup.sh    |    refazer do zero:  bash setup.sh --force
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
TEMPLATE="$ROOT/payload/CLAUDE.md.template"
TARGET="$CLAUDE_DIR/CLAUDE.md"

FORCE=0
[ "${1:-}" = "--force" ] && FORCE=1
if [ -e "$TARGET" ] && [ "$FORCE" -ne 1 ]; then
  echo "Perfil já configurado em: $TARGET"
  echo "Nada foi alterado. Para refazer do zero: bash setup.sh --force"
  exit 0
fi

echo "== Assistente de configuração do projeto =="
echo "Enter aceita o valor padrão entre colchetes."
echo

ask() { # $1 label, $2 default
  local ans
  read -r -p "$1 [$2]: " ans
  echo "${ans:-$2}"
}

EMPRESA="$(ask 'Nome da empresa' 'Minha Empresa')"
PRODUTO="$(ask 'Produto principal' 'Meu Produto')"
STACK_FRONT="$(ask 'Frontend' 'React + TypeScript + Vite + Tailwind')"
STACK_BACK="$(ask 'Backend / banco' 'Node.js + Postgres')"
PKG="$(ask 'Gerenciador de pacotes (pnpm/npm/yarn/bun)' 'pnpm')"
IDIOMA="$(ask 'Idioma das respostas' 'Português do Brasil')"
COR_PRIM="$(ask 'Cor primária (hex)' '#10293F')"
COR_SEC="$(ask 'Cor secundária (hex)' '#45E5E5')"
COR_DEST="$(ask 'Cor de destaque, só para botão e selo (hex)' '#FFB800')"
FONTE_TIT="$(ask 'Fonte dos títulos' 'Poppins')"
FONTE_CORPO="$(ask 'Fonte do corpo' 'Inter')"

mkdir -p "$CLAUDE_DIR"
if [ -e "$TARGET" ]; then
  cp "$TARGET" "$CLAUDE_DIR/CLAUDE.backup-$(date +%Y%m%d-%H%M%S).md"
  echo
  echo "(Já existia um CLAUDE.md — guardei uma cópia de backup.)"
fi

# Substituição via awk (evita problemas com & e / do sed)
awk -v e="$EMPRESA" -v p="$PRODUTO" -v sf="$STACK_FRONT" -v sb="$STACK_BACK" -v pk="$PKG" \
    -v i="$IDIOMA" -v c1="$COR_PRIM" -v c2="$COR_SEC" -v c3="$COR_DEST" \
    -v ft="$FONTE_TIT" -v fc="$FONTE_CORPO" '{
  gsub(/\{\{EMPRESA\}\}/, e);
  gsub(/\{\{PRODUTO\}\}/, p);
  gsub(/\{\{STACK_FRONT\}\}/, sf);
  gsub(/\{\{STACK_BACK\}\}/, sb);
  gsub(/\{\{PKG_MANAGER\}\}/, pk);
  gsub(/\{\{IDIOMA\}\}/, i);
  gsub(/\{\{COR_PRIMARIA\}\}/, c1);
  gsub(/\{\{COR_SECUNDARIA\}\}/, c2);
  gsub(/\{\{COR_DESTAQUE\}\}/, c3);
  gsub(/\{\{FONTE_TITULO\}\}/, ft);
  gsub(/\{\{FONTE_CORPO\}\}/, fc);
  gsub(/\{\{CMD_LINT\}\}/, pk " lint");
  gsub(/\{\{CMD_TYPECHECK\}\}/, pk " typecheck");
  gsub(/\{\{CMD_TEST\}\}/, pk " test");
  print;
}' "$TEMPLATE" > "$TARGET"

echo
echo "CLAUDE.md gerado em: $TARGET"
echo "Ajuste os comandos do portão de qualidade se o seu projeto usar outros nomes."
