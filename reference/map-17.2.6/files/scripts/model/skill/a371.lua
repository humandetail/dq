function A371_Study(skillUnit, skillType)
    local level = GetUnitAbilityLevel(skillUnit, skillType)
    local num = 0.1
    if 1 == level then
        num = 0.4
    end
    SetUnitState( skillUnit, ConvertUnitState(0x51), GetUnitState( skillUnit, ConvertUnitState(0x51) ) + num )
end

local function GetDamageToLv(realAtker)
    local level = GetUnitAbilityLevel(realAtker, GetId("A371"))
    local agi = GetHeroAgi(realAtker, true)
    local damageNum
    if 6 == level then
        damageNum = 3
    elseif 5 == level then
        damageNum = 3
    elseif 4 == level then
        damageNum = 2
    elseif 3 == level then
        damageNum = 2
    elseif 2 == level then
        damageNum = 1
    else
        damageNum = 1
    end
    return damageNum * agi
end

function A371_Atk(attacker, defUnit, realAtker)
    local index = GetUnitUserData(realAtker)
    local damage = GetDamageToLv(realAtker) 
    if IsUnitIllusion(attacker) then
        damage = damage * 0.3
    end
    if GetUnitTypeId(attacker) == GetId('H084') or GetUnitTypeId(attacker) == GetId('b235') or GetUnitTypeId(attacker) == GetId('G335') or GetUnitTypeId(attacker) == GetId('b237') then
        -- SetRealDamage( attacker, defUnit, damage )
        SetPhyDamage( attacker, defUnit, damage )
        CreateEffByUnit("T2492.mdx", defUnit, "origin", 1, 1)
    else
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
        local loc = Location(loc_x,loc_y)
        -- SetRealDamagePoint( attacker, 0, 500, loc_x, loc_y, damage)
        SetPhyDamagePoint( attacker, 0, 500, loc_x, loc_y, damage)
        CreateEffAtLoc("T2398.mdx",  loc, 0.1, 1)
        RemoveLocation(loc)
    end

end

--[[ local loc_x = GetUnitX(unit)
local loc_y = GetUnitY(unit)

local lv = GetUnitAbilityLevel(unit, GetId('A043'))
local unitAtk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
local damage = lv * 150 + unitAtk

for i = 0, 5, 1 do  
    SetRealDamagePoint( unit,i,600,loc_x,loc_y,damage) ]]