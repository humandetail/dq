
A054_Timers = {}
A054_AllTimers = {}
function A054_Action()
    local skillunit = GetTriggerUnit()
    local index = IsInTable(skillunit, Tower_ALL)
    local lifeTime = 6
    if(true == TxShow and GetUnitTypeId(skillunit) == GetId('G074')) then
        CreateEffByUnit("H036.mdx", skillunit, "origin", 6)
    elseif(true == TxShow and GetUnitTypeId(skillunit) == GetId('H016')) then
        CreateEffByUnit("Abilities\\Spells\\NightElf\\Starfall\\StarfallCaster.mdl", skillunit, "origin", 6)
    end
    local locX = GetUnitX(skillunit)
    local locY = GetUnitY(skillunit)
    local timer = A054_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.6, true, A054_time_round)
    A054_Timers[index] = timer

    timer = A054_AllTimers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, lifeTime, false, A054_time_end)
    A054_AllTimers[index] = timer
end


function A054_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A054_AllTimers)
    A054_End(index)
end

function A054_time_round( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A054_Timers)
    local skillUnit = Tower_ALL[index]
    if((nil == skillUnit or 0 >= GetUnitState(skillUnit, UNIT_STATE_LIFE)) ) then
        A054_End(index)
        return
    end
    local unit = A054_hasMon(skillUnit)
    if(nil == unit) then
        return
    end
    local damage = A054_getDamage(skillUnit)
    local x = GetUnitX(unit)
    local y = GetUnitY(unit)
    local boundary = 150
    SetRealDamagePoint( skillUnit,0,boundary,x,y,damage )
    -- 以下是范围眩晕    
    if(Has_A_Item(skillUnit)) then
        local Group = CreateGroup()
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), GetUnitLoc(skillUnit), 0, 'T120', 1, 1 )
        SetUnitUserData(temp, index)
        GroupEnumUnitsInRange(Group, x, y, boundary, null)
        local defUnit
        for _ in _loop_() do
            defUnit = FirstOfGroup(Group)
            if (nil == defUnit) then break end
            GroupRemoveUnit(Group, defUnit)
            if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then 
                IssueTargetOrder( temp, "thunderbolt", defUnit )
            end
        end
        GroupClear(Group)
        DestroyGroup(Group)
    end
    if(true == TxShow and GetUnitTypeId(skillUnit) == GetId('G074')) then
        CreateEffByUnit("H037.mdx", unit, "origin", 0.8)
    elseif(true == TxShow and GetUnitTypeId(skillUnit) == GetId('H016')) then
        CreateEffByUnit("Abilities\\Spells\\NightElf\\Starfall\\StarfallCaster.mdl", unit, "origin", 0.8)
    end
end
function A054_End( index )
    DestroyTimer(A054_AllTimers[index])
    DestroyTimer(A054_Timers[index])
    A054_Timers[index] = nil
end

function A054_hasMon(skillunit)
    local loc_x = GetUnitX(skillunit)
    local loc_y = GetUnitY(skillunit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)

    local unit
    local unit_arr = {}
    local i = 1
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and (IsUnitVisible(unit, GetOwningPlayer(skillunit)))) then 
            unit_arr[i] = unit 
            i = i + 1
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if(0 < #unit_arr) then
        return unit_arr[GetRandomInt( 1, #unit_arr )]
    else
        return nil
    end
end

function A054_getDamage(skillUnit)
    local level = GetUnitAbilityLevel(skillUnit, GetId('A054'))
    local atk = GetUnitState(skillUnit, ConvertUnitState(0x12)) + GetUnitState(skillUnit, ConvertUnitState(0x13))
    if(1 == level) then
        return 500 + atk
    elseif (2 == level) then
        return 800 + atk
    elseif (3 == level) then
        return 1100 + atk
    elseif (4 == level) then
        return 1400 + atk
    elseif (5 == level) then
        return 1700 + atk
    elseif (6 == level) then
        return 2000 + atk
    end
    if(0 == lifeTime) then
        return 0
    end
end