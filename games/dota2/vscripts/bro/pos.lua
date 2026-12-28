require("bro/last")

-- bro_pos: print the name and position of every hero
BroCommand("pos", function()
  local units = FindUnitsInRadius(
    DOTA_TEAM_GOODGUYS,
    Vector(0, 0, 0),
    nil,
    FIND_UNITS_EVERYWHERE,
    DOTA_UNIT_TARGET_TEAM_BOTH,
    DOTA_UNIT_TARGET_HERO,
    DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
    FIND_ANY_ORDER,
    false
  )

  for _, u in pairs(units) do
    local p = u:GetAbsOrigin()
    print(u:GetUnitName(), p.x, p.y, p.z)
  end
end, "bro_pos: print the name and position of every hero")
