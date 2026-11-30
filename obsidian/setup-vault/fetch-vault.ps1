param(
  [string]$Repo = 'git@github.com:bro69noscope/dotfiles.git',
  [string]$Branch = 'main',
  [switch]$Force
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'shared.ps1')

$EnabledFile = Join-Path $Obsidian 'community-plugins.json'
$Enabled = (Test-Path $EnabledFile) ? (Get-Content $EnabledFile | ConvertFrom-Json) : @()

. (Join-Path $PSScriptRoot 'dotfiles-init.ps1') -Repo $Repo -Branch $Branch

$Dotfiles = Get-Dotfiles "/$($SetupSegments -join '/')/shared.json", "/$($ConfigSegments -join '/')/"

try {
  $Shared = Get-Content (Join-Path $Dotfiles.Root @SetupSegments 'shared.json') | ConvertFrom-Json

  $Config = Join-Path $Dotfiles.Root @ConfigSegments
  $Plugins = Get-ChildItem (Join-Path $Config $PluginRel) -Directory -Name
  $Items = @($Shared.files) + ($Plugins | ForEach-Object { "$PluginRel/$_" })

  Assert-Committed $Vault $Items -Force:$Force

  foreach ($Item in $Items) {
    $Src = Join-Path $Config $Item
    if (-not (Test-Path $Src)) {
      Write-Warning "$Item not found in dotfiles"
      continue
    }

    # Obsidian removes a plugin from this list when the plugin is missing at startup.
    $Id = $Item -replace "^$([regex]::Escape($PluginRel))/", ''
    if ($Id -ne $Item -and $Id -notin $Enabled) {
      Write-Warning "Plugin $Id not enabled in Obsidian: enable it in Settings > Community plugins"
    }

    Get-ItemFiles $Src | ForEach-Object {
      $Rel = [IO.Path]::GetRelativePath($Config, $_.FullName) -replace '\\', '/'
      $Out = Join-Path $Vault $Rel
      $Exists = Test-Path $Out
      if ($Exists -and (Get-FileHash $Out).Hash -eq (Get-FileHash $_.FullName).Hash) {
        return
      }

      New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
      Copy-Item $_.FullName $Out
      Write-Host "$($Exists ? 'updated' : 'added') $Rel"
    }
  }
} finally {
  if ($Dotfiles.Clone) {
    Remove-Item -Recurse -Force $Dotfiles.Clone
  }
}
