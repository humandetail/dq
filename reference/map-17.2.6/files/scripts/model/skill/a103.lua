local japi = require "jass.japi"
local A103_units = {}
local A103_Defunit = {}
function A103_Action(unit, defUnit)
    local index = IsInTable(unit, Tower_ALL)
    -- DisplayTextToForce(GetPlayersAll(), GetUnitState(defUnit, UNIT_STATE_LIFE))
    if(Has_A_Item(unit) and IsInTable(defUnit, A103_Defunit) == -1) then
        --AddArrAny(A103_Defunit, defUnit)
        local level = GetUnitAbilityLevel(unit, GetId('A103'))
        if(GetUnitAbilityLevel(unit, GetId('A176')) > 0) then
            level = GetUnitAbilityLevel(unit, GetId('A176'))
        end
        local point = GetUnitLoc(unit)
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T099', level,8, 'q026' )
        A103_units[index] = temp
        A103_Defunit[index] = defUnit
        SetUnitUserData(temp, index)
        IssueTargetOrder( temp, "drain", defUnit )

        RemoveLocation(point)
    end
end

function A103_End( )
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    if (nil ~= A103_units[index]) then
        IssueImmediateOrder( A103_units[index], "stop" )
    end
    A103_units[index] = nil
    A103_Defunit[index] = nil
end