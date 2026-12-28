-- Server Lua cannot read the selection: keep the first unit of player 0's last order
if not TpFilterOn then
  TpFilterOn = true

  GameRules:GetGameModeEntity():SetExecuteOrderFilter(function(_, order)
    if order.issuer_player_id_const == 0 and order.units["0"] then
      TpUnit = EntIndexToHScript(order.units["0"])
    end
    return true
  end, {})
end

if not TpUnit or TpUnit:IsNull() then
  print("tp: give an order to a unit, then run tp again")
  return
end

FindClearSpaceForUnit(TpUnit, Vector(-2112, 1344, 128), true)
TpUnit:Stop()
