# Vault setup

## Quickstart

From the vault root:

```pwsh
pwsh -File setup-vault/dotfiles-init.ps1
```

## About

Shares Obsidian config between vaults. `../config/` has the same layout as a vault root.

## Scripts

| Script | Does |
| --- | --- |
| `dotfiles-init.ps1` | Updates the scripts, itself, and this README. Committed in each vault. |
| `fetch-vault.ps1` | Dotfiles to vault: copies files, overwrites changed ones. |
| `push-vault.ps1` | Vault to local dotfiles: mirrors files. Does not commit. |

Fetch and push refuse to overwrite settings files that have uncommitted changes in the target git
repo (the vault for fetch, the dotfiles for push). Add `-Force` to overwrite them.

`DOTFILES_PATH` is the local dotfiles repo. `dotfiles-init` and `fetch-vault` read it when it is
set, else they clone from GitHub. `push-vault` needs it, or `-Dotfiles`.

```pwsh
pwsh -File setup-vault/dotfiles-init.ps1   # new vault, or to get script updates
pwsh -File setup-vault/fetch-vault.ps1     # to get updates
pwsh -File setup-vault/push-vault.ps1      # after a change in Obsidian
```

Edit the scripts in dotfiles only: init overwrites the vault copies.

## What is shared

`shared.json`, paths relative to the vault root:

- `files`: shared files, such as `.obsidian/hotkeys.json`.
- `vaultOnly`: plugin files that push never copies.

Plugins: every folder in `config/.obsidian/plugins/`. Push sends every installed plugin, except the
ids in the vault's `setup-vault/local-plugins.json`. To stop sharing a plugin from dotfiles, delete
its folder in `config/`.
