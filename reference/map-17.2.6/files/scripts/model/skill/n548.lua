
local function createUnit( id, loc, skillUnit )
    local temp = CreateUnitAtLoc(Player(11), GetId(id), loc, 0)
    SetUnitUserData(temp, GetUnitUserData(skillUnit))
    AddArrAny(mon_arr, temp)
    MonKeepMove(temp)
    UnitApplyTimedLife(temp, GetId("BHwe"), 40)
    CreateDamageTrig(temp, -1)
end

function N548_Action(skillUnit)
    local loc = GetUnitLoc(skillUnit)
    createUnit('b112', loc, skillUnit)
    createUnit('b113', loc, skillUnit)
    createUnit('b114', loc, skillUnit)
end