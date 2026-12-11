local N567_Point = nil
local function N567_Action_Handler_2()
    if(nil == N567_Point) then
        return
    end
    local temp = CreateTempAndSetAbilityLv(Player(11), N567_Point, 0, 'T113', 1, 1 )
    IssueImmediateOrder( temp, "stomp" )
    RemoveLocation(N567_Point)
    N567_Point = nil
end

local function N567_Action_Handler_1()
    if(nil == N567_Point) then
        return
    end
    CreateEffAtLoc("Units\\Demon\\Infernal\\InfernalBirth.mdl", N567_Point, 1, 1.5)
    delayTimeRunFunc(N567_Action_Handler_2, 0.8)
end

function N567_Action(skillUnit)
    local skillLv = GetUnitAbilityLevel(skillUnit, GetId('N567'))
    if(0 == skillLv) then
        return
    end
    
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(skillUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2000, null)

    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and IsUnitType(unit, UNIT_TYPE_HERO)) then
            arr[#arr + 1] = unit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    if(0 < #arr) then
        local delayTime = 1.0 - skillLv * 0.05
        N567_Point = GetUnitLoc(arr[GetRandomInt( 1, #arr)])
        CreateEffAtLoc("eff_target.mdx", N567_Point, delayTime + 0.8, 1.15)
        delayTimeRunFunc(N567_Action_Handler_1, delayTime)
    end
end