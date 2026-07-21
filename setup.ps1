param([switch]$Force)
# Assistente de setup — gera o CLAUDE.md do seu projeto (Windows / PowerShell)
# Pode rodar sozinho:  powershell -ExecutionPolicy Bypass -File .\setup.ps1
# Já existe um perfil? Ele NÃO é sobrescrito. Para refazer do zero: adicione -Force

$ErrorActionPreference = 'Stop'
$Root      = $PSScriptRoot
$ClaudeDir = Join-Path $HOME '.claude'
$Template  = Join-Path $Root 'payload\CLAUDE.md.template'
$Target    = Join-Path $ClaudeDir 'CLAUDE.md'

if ((Test-Path $Target) -and -not $Force) {
  Write-Host "Perfil já configurado em: $Target" -ForegroundColor DarkGray
  Write-Host "Nada foi alterado. Para refazer do zero: .\setup.ps1 -Force"
  return
}

Write-Host "== Assistente de configuração do projeto ==" -ForegroundColor Cyan
Write-Host "Enter aceita o valor padrão entre colchetes.`n"

function Ask($label, $default) {
  $ans = Read-Host "$label [$default]"
  if ([string]::IsNullOrWhiteSpace($ans)) { return $default }
  return $ans
}

$empresa    = Ask "Nome da empresa" "Minha Empresa"
$produto    = Ask "Produto principal" "Meu Produto"
$stackFront = Ask "Frontend" "React + TypeScript + Vite + Tailwind"
$stackBack  = Ask "Backend / banco" "Node.js + Postgres"
$pkg        = Ask "Gerenciador de pacotes (pnpm/npm/yarn/bun)" "pnpm"
$idioma     = Ask "Idioma das respostas" "Português do Brasil"
$corPrim    = Ask "Cor primária (hex)" "#10293F"
$corSec     = Ask "Cor secundária (hex)" "#45E5E5"
$corDest    = Ask "Cor de destaque, só para botão e selo (hex)" "#FFB800"
$fonteTit   = Ask "Fonte dos títulos" "Poppins"
$fonteCorpo = Ask "Fonte do corpo" "Inter"

$content = Get-Content $Template -Raw
$map = @{
  '{{EMPRESA}}'        = $empresa
  '{{PRODUTO}}'        = $produto
  '{{STACK_FRONT}}'    = $stackFront
  '{{STACK_BACK}}'     = $stackBack
  '{{PKG_MANAGER}}'    = $pkg
  '{{IDIOMA}}'         = $idioma
  '{{COR_PRIMARIA}}'   = $corPrim
  '{{COR_SECUNDARIA}}' = $corSec
  '{{COR_DESTAQUE}}'   = $corDest
  '{{FONTE_TITULO}}'   = $fonteTit
  '{{FONTE_CORPO}}'    = $fonteCorpo
  '{{CMD_LINT}}'       = "$pkg lint"
  '{{CMD_TYPECHECK}}'  = "$pkg typecheck"
  '{{CMD_TEST}}'       = "$pkg test"
}
foreach ($k in $map.Keys) { $content = $content.Replace($k, $map[$k]) }

if (Test-Path $Target) {
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
  Copy-Item $Target (Join-Path $ClaudeDir "CLAUDE.backup-$stamp.md") -Force
  Write-Host "`n(Já existia um CLAUDE.md — guardei uma cópia de backup.)" -ForegroundColor Yellow
}

Set-Content -Path $Target -Value $content -Encoding UTF8
Write-Host "`nCLAUDE.md gerado em: $Target" -ForegroundColor Green
Write-Host "Ajuste os comandos do portão de qualidade se o seu projeto usar outros nomes."
