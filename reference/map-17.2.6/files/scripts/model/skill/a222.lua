local japi = require 'jass.japi'
A222_UnitArr = {}
A222_TimerUp = {}
A222_Number = {} 
A222_DefUnit = {}  --飞在空中的敌人们
local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A222_TimerUp)
    local unitArray = A222_UnitArr[index]
    local speed = 20
    local unit
    A222_Number[index] = A222_Number[index] + 1
    if (A222_Number[index] >= 31 and A222_Number[index] < 60) then
        speed = -speed
    elseif(A222_Number[index] >= 60) then
        for i = 1, #unitArray, 1 do 
            unit = unitArray[i]
            if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
                PauseUnit( unit, false )
                UnitRemoveAbility( unit, GetId("T212"))
                SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
            end
            if(nil ~= unit) then
                A222_DefUnit[IsInTable(unit, A222_DefUnit)] = {}
            end
        end
        DestroyTimer(timer)
        A222_TimerUp[index] = nil
        A222_Number[index] = nil
        A222_UnitArr[index] = nil
        A222_DefUnit[IsInTable(unit, A222_DefUnit)] = {}
        return
    end
    
    for j = 1, #unitArray, 1 do 
        unit = unitArray[j]
        if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
        end
    end
end

function A222_Action(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local unitArray= {}
    local Range = 1200
    local angle = 0
    local temp = nil
    local point = nil
    if(GetUnitTypeId(unit) == GetId('G099') and true == TxShow) then
        for i = 1, 20, 1 do
            point = GetUnitLoc(unit)
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, i * 18, "T473", 1, 3)
            RemoveLocation(point)
            SetUnitUserData(temp, index)
            point = GetUnitLoc(temp)
            IssuePointOrderLoc( temp, "impale", point)
            RemoveLocation(point)
        end
        for i = 1, 20, 1 do
            point = GetUnitLoc(unit)
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, i * 18, "T474", 1, 3)
            RemoveLocation(point)
            SetUnitUserData(temp, index)
            point = GetUnitLoc(temp)
            IssuePointOrderLoc( temp, "impale", point)
            RemoveLocation(point)
        end
    elseif(GetUnitTypeId(unit) == GetId('H057') and true == TxShow)then
        for i = 1, 20, 1 do
            point = GetUnitLoc(unit)
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, i * 18, "T279", 1, 3)
            RemoveLocation(point)
            SetUnitUserData(temp, index)
            point = GetUnitLoc(temp)
            IssuePointOrderLoc( temp, "impale", point)
            RemoveLocation(point)
        end
    else
        for i = 1, 20, 1 do
            point = GetUnitLoc(unit)
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, i * 18, "T484", 1, 3)
            RemoveLocation(point)
            SetUnitUserData(temp, index)
            point = GetUnitLoc(temp)
            IssuePointOrderLoc( temp, "impale", point)
            RemoveLocation(point)
        end
    end
    -- local skillLv = GetUnitAbilityLevel(unit, GetId('A222'))
    -- SetMagicDamagePoint( unit,0,Range,loc_x,loc_y,1000 * skillLv )
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, Range, null)
    if(unitG ~= nil)then
        local unit
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            if (nil == unit) then break end
            GroupRemoveUnit(unitG, unit)
            if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and -1 == IsInTable(unit, A222_DefUnit)) then
                PauseUnit( unit, true )
                UnitAddAbility(unit,GetId("T212"))
                UnitAddAbility(unit,GetId('Arav'))
                UnitRemoveAbility(unit,GetId('Arav'))
                AddArrAny(unitArray,unit)
                AddArrAny(A222_DefUnit,unit)
            end
        end
        GroupClear(unitG)
        if(0 < #unitArray) then
            local timer = CreateTimer()
            TimerStart(timer, 0.017, true, time_rate)
            local index = AddArrAny(A222_TimerUp, timer)
            A222_TimerUp[index] = timer
            A222_Number[index] = 0
            A222_UnitArr[index] = unitArray
            A222_DefUnit[IsInTable(unit, A222_DefUnit)] = {}
        end
    end
    DestroyGroup(unitG)
end

