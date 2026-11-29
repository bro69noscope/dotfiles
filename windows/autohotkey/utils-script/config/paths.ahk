#Include ..\core\file-helpers.ahk

SplitPath(A_LineFile, , &ConfigDirName)

StartMenuProgramData := A_ProgramsCommon "\"
StartMenuRoaming := A_Programs "\"
StartMenuScoopApps := A_Programs "\Scoop Apps\"

ScoopRoot := EnvGet("SCOOP") || EnvGet("USERPROFILE") "\scoop"
ScoopShims := ScoopRoot "\shims\"
ScoopApps := ScoopRoot "\apps\"

SharedPathsFile := FindUp(ConfigDirName, "windows\shared\paths\paths.ini")
