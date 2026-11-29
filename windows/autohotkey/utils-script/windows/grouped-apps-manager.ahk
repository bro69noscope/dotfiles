#Include ..\apps\app-launchers.ahk
#Include ..\ui\delayed-tooltip.ahk
#Include ..\core\logger.ahk
#Include ..\config\config.ahk

GroupedAppsLogFile := "logs\grouped-apps-manager.log"
TrimLogFile(GroupedAppsLogFile, 200000)
LogBlank(GroupedAppsLogFile)

SbProduction := Map(
  "find", (*) => FindWindowByExeAndTitle(StreamerbotExe, "production"),
  "start", (*) => ActivateStreamerBot(portableVersion := "production")
)

SbFtp := Map(
  "find", (*) => FindWindowByExeAndTitle(StreamerbotExe, "ftp"),
  "start", (*) => ActivateStreamerBot(portableVersion := "ftp")
)

ObsProd := Map(
  "find", (*) => FindWindowByExeAndTitle(ObsExe, "OBS", ObsPortableString),
  "start", (*) => ActivateObsProduction()
)

ObsFtp := Map(
  "find", (*) => FindWindowByExeAndTitle(ObsExe, FtpPortableString),
  "start", (*) => ActivateObsPortable(profile := "ftp")
)

ObsVcam := Map(
  "find", (*) => FindWindowByExeAndTitle(ObsExe, VcamPortableString),
  "start", (*) => ActivateObsPortable(profile := "vcam")
)

StreamAppGroups := Map(
  "production", [SbProduction, ObsProd],
  "ftp", [SbFtp, ObsFtp, ObsVcam],
  "obs", [ObsProd, ObsFtp, ObsVcam],
  "sbot", [SbProduction, SbFtp],
  "all", [SbProduction, ObsProd, SbFtp, ObsFtp, ObsVcam],
  "all-but-obs-ftp", [SbProduction, ObsProd, SbFtp]
)

QuitStreamDeckScript := StreamingRepoPath .
  "external\streamdeck\utils\quit-streamdeck\quit-streamdeck.vbs"

FindWindowByExeAndTitle(exeName, include := "", exclude := "") {
  prev := DetectHiddenWindows(true)
  try {
    for hwnd in WinGetList("ahk_exe " exeName) {
      try
        title := WinGetTitle(hwnd)
      catch
        continue
      if (include && !InStr(title, include))
        continue
      if (exclude && InStr(title, exclude))
        continue
      return hwnd
    }
    return 0
  } finally DetectHiddenWindows(prev)
}

QuitStreamDeck() {
  if FileExist(QuitStreamDeckScript) {
    cmd := Format('wscript.exe "{}"', QuitStreamDeckScript)
    RunWait(cmd)
  } else
    MsgBox "quit-streamdeck.vbs not found at:`n" QuitStreamDeckScript
}

GetStreamApps(group) {
  if group = "all" {
    apps := StreamAppGroups["production"].Clone()
    apps.Push(StreamAppGroups["ftp"]*)
    return apps
  }
  return StreamAppGroups[group].Clone()
}

; Status-only entries
StreamFeedApp := Map(
  "find", (*) => FindStreamFeedAppWindow()
)
StreamDeckProc := Map(
  "find", (*) => ProcessExist("StreamDeck.exe")
)

StreamAppPrograms := [
  ["STREAMER.BOT", [["production", SbProduction], ["ftp", SbFtp]]],
  ["FEEDAPP", [["window", StreamFeedApp]]],
  ["DECK", [["process", StreamDeckProc]]],
  ["OBS", [["production", ObsProd], ["ftp", ObsFtp], ["vcam", ObsVcam]]]
]

ShowOpenStreamApps() {
  bar := "----------------------------------------"
  text := ""
  anyOpen := false

  for program in StreamAppPrograms {
    text .= bar "`n" program[1] ":`n"
    for inst in program[2] {
      if !inst[2]["find"]()
        continue
      text .= "  [OPEN]  " inst[1] "`n"
      anyOpen := true
    }
    text .= "`n"
  }

  if !anyOpen
    text .= "nothing open. ur gay."
  MsgBox(RTrim(text, "`n"), "Open stream apps")
}

CloseStreamApps(group := "production") {
  apps := GetStreamApps(group)

  if group == "all" || group == "all-but-obs-ftp"
    QuitStreamDeck()

  pending := []
  for app in apps {
    hwnd := app["find"]()
    if !hwnd
      continue
    try
      title := WinGetTitle(hwnd)
    catch
      continue
    try
      WinClose(hwnd)
    catch as e {
      msg := "WinClose failed: '" title "' hwnd " hwnd ": " e.Message
      LogError(msg, GroupedAppsLogFile)
      continue
    }
    pending.Push({ hwnd: hwnd, title: title })
  }

  for p in pending {
    if !WinWaitClose(p.hwnd, , 8000 / 1000) {
      msg := "Failed to close: '" p.title "'"
      LogError(msg, GroupedAppsLogFile)
      DelayedToolTipMsg(msg)
    }
  }

  DelayedToolTipMsg("Closed stream apps: " group)
}

StartStreamApps(group := "production") {
  apps := GetStreamApps(group)

  if group == "all" || group == "all-but-obs-ftp"
    ActivateStreamDeck()

  for app in apps
    app["start"]()
  DelayedToolTipMsg("Started stream apps: " group)
}
