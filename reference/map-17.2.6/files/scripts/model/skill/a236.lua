local A236_UnitArr = {}
local A236_TimerUp = {}
local A236_Number = {} 
local A236_DefUnit = {}
local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A236_TimerUp)
    local unitArray = A236_UnitArr[index]
    local speed = 20
    local unit
    A236_Number[index] = A236_Number[index] + 1
    if (A236_Number[index] >= 41 and A236_Number[index] < 80) then
        speed = -speed
    elseif(A236_Number[index] >= 80) then
        for i = 1, #unitArray, 1 do 
            unit = unitArray[i]
            if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
                PauseUnit( unit, false )
                UnitRemoveAbility( unit, GetId("T212"))
                SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
            end
            if(nil ~= unit) then
                A236_DefUnit[IsInTable(unit, A236_DefUnit)] = nil
            end
        end
        DestroyTimer(timer)
        A236_TimerUp[index] = nil
        A236_Number[index] = nil
        A236_UnitArr[index] = nil
        return
    end
    for j = 1, #unitArray, 1 do 
        unit = unitArray[j]
        if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
        end
    end
end

local function A236_Skill_Point(unit,skillTarLoc)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    local unitArray= {}
    local skillLv = GetUnitAbilityLevel(unit, GetId('A236'))
    SetMagicDamagePoint(unit, 0, 200, loc_x, loc_y, 300 * skillLv)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 200, null)
    if(unitG ~= nil)then
        local unit
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            if (nil == unit) then break end
            GroupRemoveUnit(unitG, unit)
            if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and -1 == IsInTable(unit, A236_DefUnit)) then
                PauseUnit( unit, true )
                UnitAddAbility(unit,GetId("T212"))
                UnitAddAbility(unit,GetId('Arav'))
                UnitRemoveAbility(unit,GetId('Arav'))
                AddArrAny(unitArray,unit)
                AddArrAny(A236_DefUnit,unit)
            end
        end
        GroupClear(unitG)
        if(0 < #unitArray) then
            local timer = CreateTimer()
            TimerStart(timer, 0.02, true, time_rate)
            local index = AddArrAny(A236_TimerUp, timer)
            A236_TimerUp[index] = timer
            A236_Number[index] = 0
            A236_UnitArr[index] = unitArray
        end
    end
    DestroyGroup(unitG)
end

function A236_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local pointArr = {}
    local loc_x
    local loc_y
    local pointNext
    local point = GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    for i = 1, 6, 1 do
        loc_x = GetUnitX(unit) + i * 200 * Cos(math.rad(angle))
        loc_y = GetUnitY(unit) + i * 200 * Sin(math.rad(angle))
        pointNext = Location(loc_x,loc_y)
        A236_Skill_Point(unit, pointNext)
        if(true == TxShow) then
            if(GetUnitTypeId(unit) == GetId('G091')) then
                CreateEffAtLoc("Hero_DemonWitch_N1S_E_Target.mdx", pointNext, 2, 1.5) 
                CreateEffAtLoc("Hero_DemonWitch_N1S_E_Stab.mdx", pointNext, 2, 1.5) 
            else
                CreateEffAtLoc("Abilities\\Spells\\Undead\\Impale\\ImpaleMissTarget.mdl", pointNext, 2, 1.5) 
            end
        end
    end
end