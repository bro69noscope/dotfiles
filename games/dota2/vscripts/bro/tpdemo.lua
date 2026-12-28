require("bro/last")

-- Server Lua cannot read the selection: keep the first unit of player 0's last order
GameRules:GetGameModeEntity():SetExecuteOrderFilter(function(_, order)
  if order.issuer_player_id_const == 0 and order.units["0"] then
    TpUnit = EntIndexToHScript(order.units["0"])
  end
  return true
end, {})

-- bro_tpdemo: move the last ordered unit to the demo spot
BroCommand("tpdemo", function()
  if not TpUnit or TpUnit:IsNull() then
    print("bro_tpdemo: give an order to a unit, then run bro_tpdemo again")
    return
  end

  FindClearSpaceForUnit(TpUnit, Vector(-2112, 1344, 128), true)
  TpUnit:Stop()
end, "bro_tpdemo: move the last ordered unit to the demo spot")
