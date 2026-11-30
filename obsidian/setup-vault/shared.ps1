# Environment variable with the path of the local dotfiles repo.
$DotfilesVar = 'DOTFILES_PATH'

# Paths in the dotfiles repo.
$SetupSegments = @('obsidian', 'setup-vault')
$ConfigSegments = @('obsidian', 'config')

# Paths in the vault.
$Vault = Split-Path $PSScriptRoot
$Obsidian = Join-Path $Vault '.obsidian'
if (-not (Test-Path $Obsidian -PathType Container)) {
  throw "Not a vault: $Vault has no .obsidian folder. Keep this script in <vault>/setup-vault/."
}

# Plugin folders, relative to the vault root.
$PluginRel = '.obsidian/plugins'

$LocalPath = Join-Path $PSScriptRoot 'local-plugins.json'

function Get-ItemFiles([string]$Path) {
  if (Test-Path $Path -PathType Leaf) {
    Get-Item $Path
  } else {
    Get-ChildItem $Path -Recurse -File
  }
}

function Assert-Committed([string]$Root, [string[]]$Paths, [switch]$Force) {
  if ($Force -or -not $Paths) {
    return
  }

  git -C $Root rev-parse --is-inside-work-tree *> $null
  if ($LASTEXITCODE) {
    return
  }

  $Dirty = git -C $Root status --porcelain -- @Paths
  if ($Dirty) {
    throw ("Uncommitted changes in ${Root}:`n$($Dirty -join "`n")`n" +
      "Commit them, or run again with -Force to overwrite them.")
  }
}
