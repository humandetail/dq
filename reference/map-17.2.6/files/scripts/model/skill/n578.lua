
local function createUnit( id, loc, skillUnit, index )
    local temp = CreateUnitAtLoc(Player(11), GetId(id), loc, 0)
    SetUnitUserData(temp, GetUnitUserData(skillUnit))
    MonKeepMove(temp)
    RemoveGuardPosition(temp)
    UnitApplyTimedLife(temp, GetId("BHwe"), 40)
    CreateDamageTrig(temp, index)
    SetUnitState( temp, UNIT_STATE_MAX_LIFE, GetUnitState(skillUnit, UNIT_STATE_MAX_LIFE) * 0.4 )
    SetUnitState( temp, UNIT_STATE_LIFE,     GetUnitState(temp, UNIT_STATE_MAX_LIFE) )
    SetUnitState( temp, ConvertUnitState(0x20), GetUnitState( skillUnit, ConvertUnitState(0x20)))
end

function N578_Action(skillUnit)
    local loc = GetUnitLoc(skillUnit)
    local index = -1
    if(-1 ~= IsInTable(skillUnit, Mon_Mode1_0)) then
        index = 0
    elseif(-1 ~= IsInTable(skillUnit, Mon_Mode1_1)) then
        index = 1
    elseif(-1 ~= IsInTable(skillUnit, Mon_Mode1_2)) then
        index = 2
    elseif(-1 ~= IsInTable(skillUnit, Mon_Mode1_3)) then
        index = 3
    end
    createUnit('b141', loc, skillUnit, index)
    createUnit('b141', loc, skillUnit, index)
    createUnit('b141', loc, skillUnit, index)
end