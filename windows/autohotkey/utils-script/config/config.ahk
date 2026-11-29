; If the next lines fail with "Failed to open file": the junction is missing.
; Run: pwsh -File "scripts\create-junction.ps1"
#Include ..\streaming-ahk\config\general_config.ahk
#Include ..\core\file-helpers.ahk
#Include paths.ahk
#Include get-paths.ahk

WezTermTitles := Map()
for kv in ReadIniSection(FindUp(ConfigDirName, "wezterm\wezterm-instance-titles.ini"),
  "titles")
  WezTermTitles[kv[1]] := kv[2]

WezTermPaths := SharedPaths("wezterm_gui")
