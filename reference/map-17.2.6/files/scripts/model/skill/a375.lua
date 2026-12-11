local japi = require "jass.japi"



local function A375_time_over(unit)
    if nil ~= unit and 0 ~= GetUnitTypeId(unit) then
        japi.EXPauseUnit(unit, false)
    end

end

local function A375_end(unit)

    if nil ~= unit and 0 ~= GetUnitTypeId(unit) then
        UnitRemoveAbility( unit, GetId('T356') )
--[[         local temp = CreateTempAndSetAbilityLv(Player(11), GetUnitLoc(unit), 0, 'T357', 1, 1 )
        IssuePointOrderLoc( temp, "clusterrockets", GetUnitLoc(unit) ) ]]
        SetUnitVertexColor(unit, 255, 255, 255, 255)
        -- japi.EXPauseUnit(unit, true)
        -- delayTimeRunFunc(A375_time_over, 2,{unit})
        -- CreateEffByUnit("Abilities\\Spells\\Human\\Thunderclap\\ThunderclapTarget.mdl", unit, "head", 2)
    end
end

function A375_Action(unit,skillID)
    UnitAddAbility(unit, GetId("T356"))
    delayTimeRunFunc(A375_end, 10, {unit})
    SetUnitVertexColor(unit, 255, 100, 100, 255)
end