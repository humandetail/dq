local japi = require "jass.japi"
J003_Hero = {}
J003_Temp = {}

Limit_Hero = {GetId('H010')}

function J003_Action(defUnit)
    local unit = GetTriggerUnit()
    local player = GetOwningPlayer(unit)
    
    --DisplayTimedTextToPlayer( player, 0, 0, 5, GetUnitName(defUnit) )
    if(player ~= GetOwningPlayer(defUnit)) then
        DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00请选择自己的英雄单位。|r" )
        return
    end
    if(-1 ~= IsInTable(GetUnitTypeId(defUnit), Limit_Hero)) then
        for i, v in pairs(J003_Hero) do
            if(GetUnitTypeId(defUnit) == GetUnitTypeId(v)) then
                DisplayTimedTextToPlayer( player, 0, 0, 5, "|cffffcc00已经有玩家选择了|r" .. GetUnitName(defUnit) .. "。" )
                return
            end
        end
    end
    
    local playerID = GetPlayerId(player)
    J003_Hero[playerID + 1] = defUnit
    UnitRemoveAbility( unit, GetId('J003') )
    if(nil ~= DeLuYi_XiongLingHuoBan[IsInTable(defUnit, Tower_ALL)]) then
        AddArrAny(J003_Temp, DeLuYi_XiongLingHuoBan[IsInTable(defUnit, Tower_ALL)])
    end
    

    CreateEffByUnit("Abilities\\Spells\\Undead\\DarkRitual\\DarkRitualTarget.mdl", defUnit, "origin", 1, 1)
    
    if(GetArrRealLen(J003_Hero) >= GetArrRealLen(Player_Index_Arr)) then
        StartHander1()
    end
    
    --SetUnitMoveSpeed( defUnit, 400.00 )
    --SetUnitPropWindow(defUnit, GetUnitDefaultPropWindow(defUnit))
    --SetUnitTurnSpeed(defUnit, GetUnitDefaultTurnSpeed(defUnit))
    --SetUnitMoveSpeed( defUnit, 400.00 )
    
    --UnitAddAbility( defUnit, GetId('Amov') )
end
