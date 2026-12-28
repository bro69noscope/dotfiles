-- Run again the last toggle script. Each toggle script sets LastScript to its path.
Convars:RegisterCommand("toggle_last", function()
  if LastScript then
    SendToServerConsole("script_reload_code " .. LastScript)
  end
end, "Re-run last toggle script", 0)
