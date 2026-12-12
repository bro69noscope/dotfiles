; Helpers for the launchers in special-launchers.ahk
#Include ..\config\config.ahk
#Include ..\windows\window-helpers.ahk

; First path in WezTermPaths that exists, or "" if there is none
FindWezTermPath() {
  for _, path in WezTermPaths {
    if FileExist(path)
      return path
  }
  return ""
}

; WezTermPaths as a bullet list, for error messages
WezTermPathsList() {
  pretty := ""
  for line in WezTermPaths
    pretty .= "∙ " line "`n"
  return pretty
}

; Some app window need to be focused twice at launch (fixes various issues)
LaunchAndFocusTwice(idMethod, runCommand, timeout := 3000) {
  Run(runCommand)
  prevHwnd := WinExist("A")
  if !ActivateWhenReady(idMethod, { timeout: timeout, isLaunch: true })
    return false

  hwnd := idMethod()
  WinActivate(prevHwnd)
  return FocusWindow(hwnd)
}

onWezTermTertiaryStart(hwnd := 0) {
  script := FindUp(ConfigDirName, "scripts\vctabs.ps1")
  if !script {
    MsgBox "Could not find scripts\vctabs.ps1 above " ConfigDirName
    return
  }

  title := WezTermTitles["tertiary"]
  guiHwnd := WinExist(title " ahk_exe wezterm-gui.exe")
  cli := RegExReplace(WinGetProcessPath(guiHwnd), "[^\\]+$", "wezterm.exe")

  cmd := Format(
    'pwsh -NoProfile -File "{}" -Wez "{}" -GuiPid {} -Title "{}"',
    script, cli, WinGetPID(guiHwnd), title
  )
  Run(cmd)
}
