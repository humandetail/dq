local japi = require 'jass.japi'
function A072_Action( skillUnit)
    local HeroAgi = GetHeroAgi(skillUnit, false)
    SetHeroAgi( skillUnit, HeroAgi + 50, true )
end

function A072_AAA( attacker,defUnit,damage)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 280, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and unit ~= defUnit and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            if(GetUnitTypeId(defUnit) == GetId('m999') or GetUnitTypeId(defUnit) == GetId('m998')) then
                SetRealDamage(attacker, unit, damage*0.5)
            else
                SetRealDamage(attacker, unit, damage*0.4)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if(true == TxShow) then
        local eff = CreateEffAtLoc("Holy_Fire_Slam.mdx", GetUnitLoc(defUnit), 0.5,1)
        japi.EXSetEffectSpeed(eff,4)
    end
end
