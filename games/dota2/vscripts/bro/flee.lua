require("bro/last")

-- bro_flee [ms] [radius]: the closest enemy hero flees from my hero. Run again to stop.
BroCommand("flee", function(ms, radius)
  local mode = GameRules:GetGameModeEntity()

  if FleeOn then
    FleeOn = false
    mode:SetContextThink("flee", nil, 0)
    return
  end

  FleeOn = true

  local me = PlayerResource:GetSelectedHeroEntity(0)

  local foes = FindUnitsInRadius(
    me:GetTeamNumber(),
    me:GetAbsOrigin(),
    nil,
    FIND_UNITS_EVERYWHERE,
    DOTA_UNIT_TARGET_TEAM_ENEMY,
    DOTA_UNIT_TARGET_HERO,
    DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
    FIND_CLOSEST,
    false
  )

  local dummy = foes[1]
  local home = dummy:GetAbsOrigin()
  local range = tonumber(radius) or 1500

  dummy:SetMoveCapability(DOTA_UNIT_CAP_MOVE_GROUND)
  dummy:SetBaseMoveSpeed(tonumber(ms) or 350)

  mode:SetContextThink("flee", function()
    local from = me:GetAbsOrigin()
    local pos = dummy:GetAbsOrigin()
    local best, bestDist = pos, -1

    for angle = 0, 337.5, 22.5 do
      local rad = math.rad(angle)
      local p = pos + Vector(math.cos(rad), math.sin(rad), 0) * 400

      if (p - home):Length2D() <= range and GridNav:CanFindPath(pos, p) then
        local d = (p - from):Length2D()
        if d > bestDist then
          best, bestDist = p, d
        end
      end
    end

    dummy:MoveToPosition(best)
    return 0.2
  end, 0)
end, "bro_flee [ms] [radius]: closest enemy hero flees, run again to stop")
