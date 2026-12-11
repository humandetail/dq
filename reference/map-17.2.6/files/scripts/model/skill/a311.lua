local japi = require "jass.japi"

function A311_Action(unit,defUnit)
    if(nil == unit) then
        return 
    end
    local angleDefUnit = GetUnitFacing(defUnit)
    local unit_Loc = GetUnitLoc(unit)
    local defUnit_Loc = GetUnitLoc(defUnit)
    local angle = AngleBetweenPoints(unit_Loc,defUnit_Loc)

    local anglevalue = angle - angleDefUnit
    if anglevalue < 0 then
        anglevalue = 360 + anglevalue
    end
    --DisplayTextToForce(GetPlayersAll(), "攻击角度：" .. angle)
    --背后  129  125
   -- DisplayTextToForce(GetPlayersAll(), angleUnit.."攻击角度：" .. angle)
    if (0 < anglevalue and 90 > anglevalue) or (270 < anglevalue and 360 > anglevalue) then
        local damage = japi.GetEventDamage(0)
        japi.EXSetEventDamage(damage + GetHeroAgi(unit, true) * GetUnitAbilityLevel(unit, GetId('A311')) * 0.5)
        if(true == TxShow and GetUnitTypeId(unit) == GetId('G109')) then
            CreateEffByUnit("Hero_StealthAssassin_N1S_K_Target.mdx", defUnit, "chest", 0.1)
        elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H070')) then
            CreateEffByUnit("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", defUnit, "chest", 0.1)
        end
    end
end