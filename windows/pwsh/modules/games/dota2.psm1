# Dota replaces its hotkeys file on save, so a symlink breaks: copy it into the repo instead
function Save-DotaKeys {
  $src = "$env:STEAM_GAMES_PATH\..\..\userdata\104782323\570\remote\cfg\dotakeys_personal.lst"
  Copy-Item $src "$env:DOTFILES_PATH\games\dota2\dotakeys_personal.lst"
}
