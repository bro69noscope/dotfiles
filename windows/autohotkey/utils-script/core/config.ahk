; If the next lines fail with "Failed to open file": the streaming repo ahk junction is missing.
; Run: pwsh -File "scripts\create-junction.ps1"
#Include ..\streaming-ahk\config\general_config.ahk

SplitPath(A_LineFile, , &ConfigDirName)

StartMenuPathProgramData :=
  "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\"

StartMenuPathRoaming :=
  "C:\Users\ville\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\"

StartMenuPathScoopApps :=
  "C:\Users\ville\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Scoop Apps\"

ScoopShims := "C:\Users\ville\scoop\shims\"
ScoopApps := "C:\Users\ville\scoop\apps\"

FindUp(startDir, relPath) {
  dir := startDir
  Loop {
    if FileExist(dir "\" relPath)
      return dir "\" relPath
    parent := RegExReplace(dir, "\\[^\\]+$")
    if (parent = dir)
      return ""
    dir := parent
  }
}

ReadIniSection(file, section) {
  pairs := []
  try text := IniRead(file, section)
  catch
    return pairs

  for line in StrSplit(text, "`n", "`r") {
    kv := StrSplit(line, "=", " `t", 2)
    if (kv.Length = 2)
      pairs.Push(kv)
  }
  return pairs
}

SharedPathsFile := FindUp(ConfigDirName, "windows\shared\paths\paths.ini")

SharedPath(key) {
  return StrReplace(IniRead(SharedPathsFile, "paths", key), "/", "\")
}

SharedPaths(section) {
  paths := []
  for kv in ReadIniSection(SharedPathsFile, section)
    paths.Push(StrReplace(kv[2], "/", "\"))
  return paths
}

WezTermPaths := SharedPaths("wezterm_gui")

WezTermTitles := Map()
for kv in ReadIniSection(FindUp(ConfigDirName, "wezterm\wezterm-instance-titles.ini"),
  "titles")
  WezTermTitles[kv[1]] := kv[2]
