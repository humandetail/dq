local function A292_damage(unit,point,skinType,damage)
    if true == TxShow then
        if 1 == skinType then
            CreateEffAtLoc("Hero_Invoker_N3S_T_Boom1.mdx", point, 1, 2) 
            CreateEffAtLoc("Hero_Invoker_N3S_T_Boom2.mdx", point, 1, 2) 
            CreateEffAtLoc("Hero_Invoker_N3S_T_Boom3.mdx", point, 1, 2) 
        else
            CreateEffAtLoc("Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl", point, 1, 2) 
        end
    end
    local divisor = math.modf(DistanceBetweenPoints(GetUnitLoc(unit),point)/1000) * 0.5
    if(2 < divisor)then
        divisor = 2
    end
    local damageNow = damage * (1 + divisor)
    SetRealDamagePoint( unit,0,400,GetLocationX(point),GetLocationY(point),damageNow )
end
local japi = require 'jass.japi'

local function A292_Cast(unit,point,skinType,damage)
    local time = 0.7
    if true == TxShow then
        if 1 == skinType then
            local eff = CreateEffAtLoc("Hero_Invoker_N3S_T_Start.MDX", point, time, 2) 
            japi.EXSetEffectSpeed(eff,2.5)
        else
            CreateEffAtLoc("Abilities\\Spells\\Items\\VampiricPotion\\VampPotionCaster.mdl", point, time, 2) 
        end
    end
    
    delayTimeRunFunc( A292_damage, time, {unit,point,skinType,damage})
end

function A292_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
 
    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local unitInt = GetHeroInt(unit, true)
    local damage = (3 + fireLv * 0.8) * unitInt

    A292_Cast(unit,skillTarLoc,skinType,damage)
    
    if Has_A_Item(unit) then
        local unitG = CreateGroup()
        local defUnit
        local playerID = GetPlayerId(GetOwningPlayer(unit))
        GroupEnumUnitsInRange(unitG, 0, 0, 10000, null)
        for _ in _loop_() do
            defUnit = FirstOfGroup(unitG)
            if (nil == defUnit) then break end
            GroupRemoveUnit(unitG, defUnit)
            --英雄所受的伤害
            if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and UnitIsHero(defUnit) and (IsGoldMonster(defUnit) or IsPlayerMonster(playerID,defUnit)) ) then
                A292_Cast(unit,GetUnitLoc(defUnit),skinType,damage)
            end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)  
    end
end