param(
  [string]$Dotfiles,
  [switch]$Force
)

$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot 'shared.ps1')

if (-not $Dotfiles) {
  $Dotfiles = [Environment]::GetEnvironmentVariable($DotfilesVar)
}

if (-not $Dotfiles) {
  throw "No dotfiles repo: set $DotfilesVar or give the repo root with -Dotfiles."
}

$Config = Join-Path $Dotfiles @ConfigSegments
if (-not (Test-Path $Config -PathType Container)) {
  throw "Not the dotfiles repo: $Config does not exist. Give the repo root with -Dotfiles."
}

$Shared = Get-Content (Join-Path $Dotfiles @SetupSegments 'shared.json') | ConvertFrom-Json
$VaultOnly = @($Shared.vaultOnly)

$Local = @()
if (Test-Path $LocalPath) {
  $Local = @(Get-Content $LocalPath | ConvertFrom-Json)
}

$Plugins = Get-ChildItem (Join-Path $Vault $PluginRel) -Directory -Name |
  Where-Object { $_ -notin $Local }

$Items = @($Shared.files) + ($Plugins | ForEach-Object { "$PluginRel/$_" })

$ConfigRel = $ConfigSegments -join '/'
Assert-Committed $Dotfiles ($Items | ForEach-Object { "$ConfigRel/$_" }) -Force:$Force

foreach ($Item in $Items) {
  $Src = Join-Path $Vault $Item
  if (-not (Test-Path $Src)) {
    Write-Warning "$Item not found in the vault"
    continue
  }

  $Keep = @{}

  Get-ItemFiles $Src | ForEach-Object {
    $Rel = [IO.Path]::GetRelativePath($Vault, $_.FullName) -replace '\\', '/'
    if ($Rel -in $VaultOnly) {
      return
    }

    $Keep[$Rel] = $true
    $Out = Join-Path $Config $Rel
    New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
    Copy-Item $_.FullName $Out
  }

  $Dst = Join-Path $Config $Item
  if (-not (Test-Path $Dst)) {
    continue
  }

  Get-ItemFiles $Dst | ForEach-Object {
    $Rel = [IO.Path]::GetRelativePath($Config, $_.FullName) -replace '\\', '/'
    if (-not $Keep[$Rel]) {
      Remove-Item $_.FullName
    }
  }
}

git -C $Dotfiles status --short -- $ConfigRel
