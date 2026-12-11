
function A361_Atk(unit, defUnit)
    local level = GetUnitAbilityLevel(unit, GetId('A361'))
    local damage = math.ceil(GetUnitState(defUnit, UNIT_STATE_LIFE) * level * 0.01)
    if IsShopBoss(defUnit) then
        damage = damage * 0.5
    end
    SetPhyDamage( unit, defUnit, damage )
end



function A361_Dead(unit, deathUnit)
    local maxlife = GetUnitState(deathUnit, UNIT_STATE_MAX_LIFE) * 0.2
    SetPhyDamagePoint(unit, 0, 400, GetUnitX(deathUnit), GetUnitY(deathUnit), maxlife)
    CreateEffAtLoc("Z033.mdx", GetUnitLoc(deathUnit), 1, 0.6)
end