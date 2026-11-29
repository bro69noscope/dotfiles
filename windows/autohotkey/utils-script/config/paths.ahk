#Include ..\core\file-helpers.ahk

SplitPath(A_LineFile, , &ConfigDirName)

StartMenuPathProgramData :=
  "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\"

StartMenuPathRoaming :=
  "C:\Users\ville\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\"

StartMenuPathScoopApps :=
  "C:\Users\ville\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Scoop Apps\"

ScoopShims := "C:\Users\ville\scoop\shims\"
ScoopApps := "C:\Users\ville\scoop\apps\"

SharedPathsFile := FindUp(ConfigDirName, "windows\shared\paths\paths.ini")
