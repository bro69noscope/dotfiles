-- bro_fast [scale]: set the game time scale to scale. Run again to set it back to 1.
BroCommand("fast", function(scale)
  if Convars:GetFloat("host_timescale") ~= 1 then
    SendToServerConsole("host_timescale 1")
  else
    SendToServerConsole("host_timescale " .. (tonumber(scale) or 500))
  end
end, "bro_fast [scale]: speed up game time (default 500), run again to set it back to 1")
