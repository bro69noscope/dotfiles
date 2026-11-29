#Include ..\..\config\config.ahk

NvimCfgEnvVar := "NVIM_CONFIG_PATH"

GetNvimConfigPath() {
  path := EnvGet(NvimCfgEnvVar)
  if path = "" {
    path := "C:/Users/ville/myfiles/dotfiles/nvim-config3.0"
    MsgBox(NvimCfgEnvVar " env var is not set, falling back to:`n" path,
      "nvim-scratch", "Icon!")
  }
  return StrReplace(path, "\", "/")
}

NvimConfigPath := GetNvimConfigPath()
ScratchDir := A_Temp "\nvim-scratch"
LoopScript := ScratchDir "\loop.ps1"
ReqFile := ScratchDir "\request.txt"
DoneFlag := ScratchDir "\done.flag"
ErrFlag := ScratchDir "\err.flag"
PidFile := ScratchDir "\shell.pid"
ScratchTitle := "[[NVIM-SCRATCH]]"
ScratchHwnd := 0
LastActiveHwnd := 0
NvimRunning := false

DirExist(ScratchDir) || DirCreate(ScratchDir)
KillStaleScratchShell()
WriteLoopScript()

for f in [ReqFile, DoneFlag, ErrFlag]
  if FileExist(f)
    FileDelete(f)
OnExit((*) => KillStaleScratchShell())

if LaunchScratchShell()
  WinHide("ahk_id " ScratchHwnd)
SetTimer(CheckErrFlag, 500)

ClipAndOpenNvimScratch() {
  if NvimRunning {
    OpenNvimScratch()
    return
  }

  ClipWait(1)
  savedClip := A_Clipboard
  A_Clipboard := ""
  Send("^{Insert}")
  if !ClipWait(0.1, 1) {
    A_Clipboard := savedClip
    ToolTip("No text selected to copy to clipboard")

    ; solve some ux issues by exiting nvim pending operator mode that could be triggered
    ; by the ^c copy command. Usually harmless to send, especially since, if no clip
    ; data was populated, we had no selection that could've been lost
    Send("{Esc}")

    SetTimer(() => ToolTip(), -1000)
    return
  }
  OpenNvimScratch()
}

OpenNvimScratch() {
  ; buffer content will be set from clipboard register in nvim autocommand
  global LastActiveHwnd, NvimRunning
  DetectHiddenWindows(true)

  if NvimRunning {
    WinActivate("ahk_id " ScratchHwnd)
    return
  }

  LastActiveHwnd := WinExist("A")

  if !(ScratchHwnd && WinExist("ahk_id " ScratchHwnd)) {
    NvimRunning := false
    if !LaunchScratchShell()
      return
  }

  if FileExist(DoneFlag)
    FileDelete(DoneFlag)

  file := ScratchDir "\scratch_" FormatTime(, "yyyyMMdd_HHmmss") ".md"
  tmp := ReqFile ".tmp"
  FileAppend(file, tmp, "UTF-8-RAW")
  FileMove(tmp, ReqFile, 1)
  NvimRunning := true

  WinShow("ahk_id " ScratchHwnd)
  WinActivate("ahk_id " ScratchHwnd)
  SetTimer(CheckDoneFlag, 100)
}

LaunchScratchShell() {
  global ScratchHwnd
  gui := ""
  for _, path in WezTermPaths
    if FileExist(path) {
      gui := path
      break
    }
  if gui = "" {
    pretty := ""
    for line in WezTermPaths
      pretty .= "∙ " line "`n"
    MsgBox(
      "Could not find wezterm-gui.exe at any of:`n`n" pretty
      "`n(see WezTermPaths in " ConfigDirName
    )
    return false
  }
  cmd := Format('"{}" start -- pwsh -NoProfile -NoLogo -File "{}"', gui, LoopScript)
  Run(cmd)

  ; match on the exact title set by loop.ps1, wezterm also spawns transient helper
  ; windows at startup (e.g. "wgl extension probing window") that must not be picked
  SetTitleMatchMode(3)

  loop 150 {
    Sleep(50)
    if hwnd := WinExist(ScratchTitle " ahk_exe wezterm-gui.exe") {
      ScratchHwnd := hwnd
      return true
    }
  }
  MsgBox("Could not find the nvim scratch wezterm window after launching it")
  return false
}

WriteLoopScript() {
  nl := "`n"
  content := "$esc = [char]27" nl
    . "$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('" ScratchTitle "'))" nl
    . '[Console]::Write("$esc]1337;SetUserVar=USER_SET_WEZTERM_TITLE=$b64$esc\")' nl
    . '$PID | Set-Content -NoNewline -Encoding utf8 "' PidFile '"' nl
    . '$cfg = "' NvimConfigPath '"' nl
    . '& nvim --cmd "set rtp^=$cfg" --cmd "let g:nvim_scratch = 1" -u "$cfg/init.lua"' nl
    .
    '# nvim is never meant to exit in the scratch flow, any exit is a signal to self heal' nl
    . 'New-Item "' ErrFlag '" -ItemType File | Out-Null' nl

  if FileExist(LoopScript)
    FileDelete(LoopScript)
  FileAppend(content, LoopScript, "UTF-8-RAW")
}

KillStaleScratchShell() {
  if !FileExist(PidFile)
    return

  pid := Integer(RegExReplace(FileRead(PidFile, "UTF-8"), "[^\d]"))
  FileDelete(PidFile)

  if !ProcessExist(pid)
    return

  cmd := Format('taskkill /T /F /PID {}', pid)
  RunWait(cmd, , "Hide")
}

StopNvimScratch() {
  global NvimRunning, ScratchHwnd
  SetTimer(CheckDoneFlag, 0)
  KillStaleScratchShell()
  NvimRunning := false
  ScratchHwnd := 0

  ToolTip("nvim scratch stopped")
  SetTimer(() => ToolTip(), -1500)
}

CheckDoneFlag() {
  global NvimRunning
  DetectHiddenWindows(true)
  if !WinExist("ahk_id " ScratchHwnd) {
    SetTimer(CheckDoneFlag, 0)
    NvimRunning := false
    return
  }
  if !FileExist(DoneFlag)
    return
  FileDelete(DoneFlag)
  SetTimer(CheckDoneFlag, 0)
  NvimRunning := false
  WinHide("ahk_id " ScratchHwnd)
  if LastActiveHwnd && WinExist("ahk_id " LastActiveHwnd)
    WinActivate("ahk_id " LastActiveHwnd)
}

CheckErrFlag() {
  global NvimRunning
  if !FileExist(errFlag)
    return
  FileDelete(errFlag)
  SetTimer(CheckDoneFlag, 0)
  NvimRunning := false

  ; the old window is still closing, wait for it so the relaunch doesn't match it by title
  DetectHiddenWindows(true)
  loop 40 {
    if !WinExist("ahk_id " ScratchHwnd)
      break
    Sleep(50)
  }

  ToolTip("nvim scratch exited unexpectedly, relaunching it")
  SetTimer(() => ToolTip(), -1500)
  if LaunchScratchShell()
    WinHide("ahk_id " ScratchHwnd)
}
