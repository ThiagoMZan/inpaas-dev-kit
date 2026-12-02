param(
  [string]$KnowledgePath = (Join-Path (Split-Path $PSScriptRoot -Parent) '..\inpaas-ai-knowledge'),
  [string[]]$Targets = @(
    (Join-Path $HOME '.claude\skills'),
    (Join-Path $HOME '.codex\skills')
  )
)

# Liga cada skill de inpaas-ai-knowledge/skills nas pastas de skills dos agentes
# (Claude Code e Codex) por junction. Assim, atualizar a base (git pull ou
# update-ai-knowledge.ps1) já atualiza as skills, sem cópias divergentes.
# Uma pasta real com o mesmo nome nunca é sobrescrita.

$ErrorActionPreference = 'Stop'
$skillsRoot = [System.IO.Path]::GetFullPath((Join-Path $KnowledgePath 'skills'))

if (-not (Test-Path -LiteralPath $skillsRoot)) {
  throw ('Pasta de skills não encontrada: ' + $skillsRoot + '. Execute update-ai-knowledge.ps1 antes.')
}

$skills = Get-ChildItem -LiteralPath $skillsRoot -Directory |
  Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') }

if (-not $skills) {
  Write-Host 'Nenhuma skill encontrada.'
  return
}

foreach ($target in $Targets) {
  $agentRoot = Split-Path $target -Parent
  if (-not (Test-Path -LiteralPath $agentRoot)) {
    Write-Host ('Ignorado (agente não instalado): ' + $agentRoot)
    continue
  }
  New-Item -ItemType Directory -Force -Path $target | Out-Null

  foreach ($skill in $skills) {
    $link = Join-Path $target $skill.Name
    $existing = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue

    if ($existing) {
      if ($existing.LinkType -eq 'Junction' -or $existing.LinkType -eq 'SymbolicLink') {
        if ([System.IO.Path]::GetFullPath([string]$existing.Target) -eq $skill.FullName) {
          Write-Host ('OK      ' + $link)
          continue
        }
        $existing.Delete()
      } else {
        Write-Warning ('Pasta real já existe e foi preservada: ' + $link)
        continue
      }
    }

    New-Item -ItemType Junction -Path $link -Target $skill.FullName | Out-Null
    Write-Host ('Linked  ' + $link + ' -> ' + $skill.FullName) -ForegroundColor Green
  }
}
