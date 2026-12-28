# The paths below are built at load time: an unset var would give a wrong path silently

# -> Vars set by powershell profile:
if (-not $env:DOTFILES_PATH) {
  throw "Env var DOTFILES_PATH is not set. Load the PowerShell profile first."
}

# -> Vars set by registry-env-vars.ps1:
$registryVars = & "$env:DOTFILES_PATH\windows\env\registry-env-vars.ps1"
foreach ($name in $registryVars.Keys) {
  if (-not [Environment]::GetEnvironmentVariable($name)) {
    throw "Env var $name is not set. Run Set-RegistryEnvVars."
  }
}

$dotfilesConfig = @{

  "PowerShell profile" = @{
    "source" = "$env:DOTFILES_PATH\windows\pwsh\Microsoft.PowerShell_profile.ps1"
    "target" = "$HOME\OneDrive\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"
  }

  "Git config" = @{
    "source" = "$env:DOTFILES_PATH\.gitconfig"
    "target" = "$HOME\.gitconfig"
  }

  "Git Bash bashrc" = @{
    "source" = "$env:DOTFILES_PATH\git-bash\.bashrc"
    "target" = "$HOME\.bashrc"
  }

  "Git Bash inputrc" = @{
    "source" = "$env:DOTFILES_PATH\git-bash\.inputrc"
    "target" = "$HOME\.inputrc"
  }

  "Git Bash minttyrc" = @{
    "source" = "$env:DOTFILES_PATH\git-bash\.minttyrc"
    "target" = "$HOME\.minttyrc"
  }

  "Lazygit config" = @{
    "source" = "$env:DOTFILES_PATH\lazygit\lazygit-config.yml"
    "target" = "$HOME\AppData\Local\lazygit\config.yml"
  }

  "Alacritty config" = @{
    "source" = "$env:DOTFILES_PATH\alacritty\alacritty.toml"
    "target" = "$HOME\AppData\Roaming\alacritty\alacritty.toml"
  }

  "VS Code keybinds" = @{
    "source" = "$env:DOTFILES_PATH\vscode\keybindings.json"
    "target" = "$HOME\AppData\Roaming\Code\User\keybindings.json"
  }

  "VS Code settings" = @{
    "source" = "$env:DOTFILES_PATH\vscode\settings.json"
    "target" = "$HOME\AppData\Roaming\Code\User\settings.json"
  }

  "Wezterm config" = @{
    "source" = "$env:DOTFILES_PATH\wezterm"
    "target" = "$HOME\.config\wezterm"
  }

  "Nvim config" = @{
    "source"  = "$env:NVIM_CONFIG_PATH"
    "target" = "$HOME\AppData\Local\nvim\"
  }

  "Starship config" = @{
    "source"  = "$env:DOTFILES_PATH\starship\starship.toml"
    "target" = "$HOME\.config\starship.toml"
  }

  "Claude keybinds" = @{
    "source"  = "$env:DOTFILES_PATH\.claude\keybindings.json"
    "target" = "$HOME\.claude\keybindings.json"
  }

  "Claude settings" = @{
    "source"  = "$env:DOTFILES_PATH\.claude\settings.json"
    "target" = "$HOME\.claude\settings.json"
  }

  "Claude md" = @{
    "source"  = "$env:DOTFILES_PATH\.claude\CLAUDE.md"
    "target" = "$HOME\.claude\CLAUDE.md"
  }

  # Skills: cannot symlink the whole folder because ~\.claude\skills\synced is managed externally
  "Claude skill nvim-qf-notes" = @{
    "source"  = "$env:DOTFILES_PATH\.claude\skills\nvim-qf-notes"
    "target" = "$HOME\.claude\skills\nvim-qf-notes"
  }

  # Yazi: cannot symlink the whole folder because of interactions with the package manager
  "Yazi general config" = @{
    "source"  = "$env:DOTFILES_PATH\yazi-config\yazi.toml"
    "target" = "$HOME\AppData\Roaming\yazi\config\yazi.toml"
  }

  "Yazi package" = @{
    "source"  = "$env:DOTFILES_PATH\yazi-config\package.toml"
    "target" = "$HOME\AppData\Roaming\yazi\config\package.toml"
  }

  "Yazi theme" = @{
    "source"  = "$env:DOTFILES_PATH\yazi-config\theme.toml"
    "target" = "$HOME\AppData\Roaming\yazi\config\theme.toml"
  }

  "Yazi keymap" = @{
    "source"  = "$env:DOTFILES_PATH\yazi-config\keymap.toml"
    "target" = "$HOME\AppData\Roaming\yazi\config\keymap.toml"
  }

  "Yazi init.lua" = @{
    "source"  = "$env:DOTFILES_PATH\yazi-config\init.lua"
    "target" = "$HOME\AppData\Roaming\yazi\config\init.lua"
  }

  "Yazi scripts" = @{
    "source"  = "$env:DOTFILES_PATH\yazi-config\scripts"
    "target" = "$HOME\AppData\Roaming\yazi\config\scripts"
  }

  "Zellij config" = @{
    "source"  = "$env:DOTFILES_PATH\zellij\config.kdl"
    "target" = "$HOME\AppData\Roaming\Zellij\config\config.kdl"
  }

  "Dota2 vscripts" = @{
    "source"  = "$env:DOTFILES_PATH\games\dota2\vscripts\bro"
    "target" = "$env:STEAM_GAMES_PATH\dota 2 beta\game\core\scripts\vscripts\bro"
  }

  "Dota2 autoexec" = @{
    "source"  = "$env:DOTFILES_PATH\games\dota2\cfg\autoexec.cfg"
    "target" = "$env:STEAM_GAMES_PATH\dota 2 beta\game\dota\cfg\autoexec.cfg"
  }
}


function Sync-Symlinks {
  foreach ($item in $dotfilesConfig.GetEnumerator()) {
    $source = $item.Value.source
    $target = $item.Value.target

    if (-not (Test-Path $source)) {
      Write-Host "Source not found: $source. Skipping."
      continue
    }

    $isDirectory = (Get-Item $source) -is [System.IO.DirectoryInfo]

    if (Test-Path $target) {
      # Check if target is already a symlink pointing to our source
      $existingLink = Get-Item $target -ErrorAction SilentlyContinue
      if ($existingLink.LinkType -eq "SymbolicLink" -and $existingLink.Target -eq $source) {
        Write-Host "Symlink already exists and is correct for $($item.Key). Skipping."
        continue
      }
      Remove-Item $target -Force -Recurse
    }

    if ($isDirectory) {
      $command = "cmd /c mklink /D `"$target`" `"$source`""
    } else {
      $command = "cmd /c mklink `"$target`" `"$source`""
    }

    $result = Invoke-Expression $command
    if ($LASTEXITCODE -eq 0) {
      Write-Host "Linked $($item.Key): $target -> $source" -ForegroundColor Green
    } else {
      Write-Host "Failed to link $($item.Key): $target -> $source" -ForegroundColor Red
      Write-Host "Error: $result" -ForegroundColor Red
    }
  }
}

# Don't run automatically, require explicit execution
Write-Host "To sync dotfiles symlinks, run the Sync-Symlinks function."
