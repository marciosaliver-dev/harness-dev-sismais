# Harness Dev — Instalador (Windows / PowerShell)
# Uso:  powershell -ExecutionPolicy Bypass -File .\install.ps1
# O que faz: faz backup do que existir, copia agentes/comandos/skills e configura Claude Code + OpenCode.
# Não envia nenhuma chave ou segredo — só configuração.

$ErrorActionPreference = 'Stop'
$Root      = $PSScriptRoot
$Payload   = Join-Path $Root 'payload'
$ClaudeDir = Join-Path $HOME '.claude'
$OpenDir   = Join-Path $HOME '.config\opencode'
$Stamp     = Get-Date -Format 'yyyyMMdd-HHmmss'
$Backup    = Join-Path $ClaudeDir "backups\harness-dev-$Stamp"

Write-Host "== Harness Dev ==" -ForegroundColor Cyan
Write-Host "Instalando em: $ClaudeDir`n"

foreach ($d in @('agents','commands','skills','backups')) {
  New-Item -ItemType Directory -Force -Path (Join-Path $ClaudeDir $d) | Out-Null
}
New-Item -ItemType Directory -Force -Path $Backup | Out-Null

function Backup-IfExists($path) {
  if (Test-Path $path) {
    $rel = $path.Substring($ClaudeDir.Length).TrimStart('\')
    $dest = Join-Path $Backup $rel
    New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
    Copy-Item $path $dest -Recurse -Force
  }
}

# 1) Agentes de desenvolvimento
Write-Host "-> Copiando agentes de desenvolvimento..."
Get-ChildItem (Join-Path $Payload 'agents') -Filter *.md | ForEach-Object {
  $dst = Join-Path $ClaudeDir "agents\$($_.Name)"
  Backup-IfExists $dst
  Copy-Item $_.FullName $dst -Force
}

# 2) Comandos
Write-Host "-> Copiando comandos..."
Get-ChildItem (Join-Path $Payload 'commands') -Filter *.md | ForEach-Object {
  $dst = Join-Path $ClaudeDir "commands\$($_.Name)"
  Backup-IfExists $dst
  Copy-Item $_.FullName $dst -Force
}

# 3) Skills
Write-Host "-> Copiando skills..."
Get-ChildItem (Join-Path $Payload 'skills') -Directory | ForEach-Object {
  $dst = Join-Path $ClaudeDir "skills\$($_.Name)"
  Backup-IfExists $dst
  Copy-Item $_.FullName $dst -Recurse -Force
}

# 4) settings.json do Claude Code — só instala se não existir
$settingsSrc = Join-Path $Payload 'config\claude\settings.json'
$settingsDst = Join-Path $ClaudeDir 'settings.json'
if (Test-Path $settingsDst) {
  Copy-Item $settingsSrc (Join-Path $ClaudeDir 'settings.harness-example.json') -Force
  Write-Host "   (já existe settings.json — deixei settings.harness-example.json para comparar)" -ForegroundColor Yellow
} else {
  Copy-Item $settingsSrc $settingsDst -Force
  Write-Host "   settings.json instalado."
}

# 5) opencode.json — mesma regra conservadora
$ocSrc = Join-Path $Payload 'config\opencode\opencode.json'
$ocDst = Join-Path $OpenDir 'opencode.json'
if (Get-Command opencode -ErrorAction SilentlyContinue) {
  New-Item -ItemType Directory -Force -Path $OpenDir | Out-Null
  if (Test-Path $ocDst) {
    Copy-Item $ocSrc (Join-Path $OpenDir 'opencode.harness-example.json') -Force
    Write-Host "-> OpenCode: já existe opencode.json — deixei opencode.harness-example.json para comparar." -ForegroundColor Yellow
  } else {
    Copy-Item $ocSrc $ocDst -Force
    Write-Host "-> OpenCode: opencode.json instalado."
  }
  Write-Host "   Autentique os provedores com: opencode auth login   (depois confira com: opencode models)" -ForegroundColor DarkGray
} else {
  Write-Host "-> OpenCode não encontrado no PATH — pulei a configuração dele." -ForegroundColor DarkGray
  Write-Host "   Quer o roteamento de modelos? Instale em https://opencode.ai e rode este instalador de novo." -ForegroundColor DarkGray
}

Write-Host "`nBackup do que foi substituído: $Backup" -ForegroundColor DarkGray

# 6) Perfil do projeto — só na primeira vez
$claudeMd = Join-Path $ClaudeDir 'CLAUDE.md'
if (Test-Path $claudeMd) {
  Write-Host "`nPerfil já configurado (CLAUDE.md encontrado) — mantido sem alterações." -ForegroundColor DarkGray
} else {
  Write-Host ""
  & (Join-Path $Root 'setup.ps1')
}

# 7) Ralph loop — plugin opcional (não vem no pacote; ligado pelo próprio Claude Code)
Write-Host "`n-> Modo /auto ralph (opcional):" -ForegroundColor DarkGray
Write-Host "   O loop auto-corretivo usa o plugin 'ralph-loop'. Sem ele, /auto e /auto-smart" -ForegroundColor DarkGray
Write-Host "   rodam normal (passada única); só o modo 'ralph' fica indisponível." -ForegroundColor DarkGray
Write-Host "   Pra ligar, no Claude Code:  /plugin  (procure e instale 'ralph-loop')." -ForegroundColor DarkGray

Write-Host "`n== Concluído! ==" -ForegroundColor Green
Write-Host "Abra o Claude Code e digite /help. Comece por /fazer para um plano antes de qualquer mudança."
Write-Host "Fluxo autônomo: /auto (1 gate) ou /auto-smart (modelo forte planeja, rápido executa)."
