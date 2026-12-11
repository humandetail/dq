local japi = require "jass.japi"
local A066_Temps = {}
local A066_Timer_Count = {}
local A066_Create_Count = {}
local A066_Create_Max_Count = {}
local A066_Timer_Sum = {}
local A066_Timer_ComeBack = {}
local A066_Timer_Atk = {}

local function skill_end( index )
    local monArr = A066_Temps[index]
    local timer = A066_Timer_Count[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = A066_Timer_Sum[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = A066_Timer_ComeBack[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = A066_Timer_Atk[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    
    if(nil ~= monArr) then
        for i, v in pairs(monArr) do
            if(nil ~= v) then
                RemoveUnit(v)
            end
        end
    end
    A066_Temps[index] = nil
    A066_Timer_Count[index] = nil
    A066_Timer_Sum[index] = nil
    A066_Create_Count[index] = nil
    A066_Create_Max_Count[index] = nil
    A066_Timer_ComeBack[index] = nil
    A066_Timer_Atk[index] = nil
end
local function Create_Count(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A066_Timer_Count)
    local unit = Tower_ALL[index]
    if(nil == unit) then
        skill_end(index)
    end
    local point = GetUnitLoc(unit)
    local monArr = A066_Temps[index]
    local tempName = 'q011' 
    if(GetUnitTypeId(unit) == GetId('G022')) then
        tempName = 'q012'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T057', 1, 20, tempName) 
    if(Has_A_Item(unit)) then
        UnitAddAbility(temp, GetId("T061"))
    end
    SetUnitUserData(temp, index)
    AddArrAny(monArr, temp)

    A066_Create_Count[index] = A066_Create_Count[index] + 1
    if(A066_Create_Count[index] >= A066_Create_Max_Count[index]) then
        DestroyTimer(timer)
        return
    end
end
local function Skill_Over_Handler( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A066_Timer_ComeBack)
    skill_end(index)
end
local function Skill_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A066_Timer_Sum)
    local timerATK = A066_Timer_Atk[index]
    if(nil ~= timerATK) then
        DestroyTimer(timerATK)
        A066_Timer_Atk[index] = nil
    end
    local monArr = A066_Temps[index]
    local unit = Tower_ALL[index]
    if(nil == unit) then
        skill_end(index)
    end

    if(nil ~= monArr) then
        for i, v in pairs(monArr) do
            if(nil ~= v) then
                SetUnitMoveSpeed( v, 700 )
                IssuePointOrderLoc( v, "move", GetUnitLoc(unit) )
            end
        end
    end

    local timer = CreateTimer()
    TimerStart(timer, 1, false, Skill_Over_Handler)
    A066_Timer_ComeBack[index] = timer
end
local function Atk_Count( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A066_Timer_Atk)
    local monArr = A066_Temps[index]
    local unit = Tower_ALL[index]
    if(nil == unit or nil == monArr) then
        skill_end(index)
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
    local mon
    local unit_arr = {}
    local i = 1
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE) and (IsUnitVisible(mon, GetOwningPlayer(unit)))) then 
            unit_arr[i] = mon 
            i = i + 1
        end
        if (nil == mon) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    
    i = 0
    if(0 == #unit_arr) then
        if(nil ~= A066_Timer_Atk[index]) then
            for i, v in pairs(monArr) do
                if(nil ~= v) then
                    if(900 < GetDistance(v, unit)) then
                        IssuePointOrderLoc( v, "move", GetUnitLoc(unit) )
                    else
                        IssueImmediateOrder( v, "stop" )
                    end
                end
            end
        end
        return
    end

    for i, v in pairs(monArr) do
        if(nil ~= v) then
            if(900 < GetDistance(v, unit)) then
                IssuePointOrderLoc( v, "move", GetUnitLoc(unit) )
            elseif("move" == OrderId2String( GetUnitCurrentOrder(v))) then
                IssueTargetOrder( v, "attack", unit_arr[GetRandomInt( 1, #unit_arr )])
            end
        end
    end
end

local function GetCount( level )
    if(1 == level) then
        return 8
    elseif(2 == level) then
        return 10
    elseif(3 == level) then
        return 12
    elseif(4 == level) then
        return 14
    elseif(5 == level) then
        return 16
    elseif(6 == level) then
        return 18
    end
    return 0
end

function A066_Skill( )
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    local level = GetUnitAbilityLevel(unit, GetId('A066'))
    skill_end(index)
    local monArr = {}
    A066_Temps[index] = monArr
    local max_count = GetCount(level)
    if(Has_A_Item(unit)) then
        max_count = max_count + 8
    end
    A066_Create_Max_Count[index] = max_count
    A066_Create_Count[index] = 0
    local timer = CreateTimer()
    TimerStart(timer, 0.1, true, Create_Count)
    A066_Timer_Count[index] = timer
    timer = CreateTimer()
    TimerStart(timer, 16, false, Skill_Over)
    A066_Timer_Sum[index] = timer
    timer = CreateTimer()
    TimerStart(timer, 1, true, Atk_Count)
    A066_Timer_Atk[index] = timer
end

local function GetDamage( skillUnit )
    local level = GetUnitAbilityLevel(skillUnit, GetId('A066'))
    local HeroInt = GetHeroInt(skillUnit, true)
    local damage
    if(1 == level) then
        damage = 1 * HeroInt + 200
    elseif(2 == level) then
        damage = 1.2 * HeroInt + 250
    elseif(3 == level) then
        damage = 1.4 * HeroInt + 300
    elseif(4 == level) then
        damage = 1.6 * HeroInt + 350
    elseif(5 == level) then
        damage = 1.8 * HeroInt + 400
    elseif(6 == level) then
        damage = 2.0 * HeroInt + 500
    end
    return damage
end

function A066_Damage(temp, defUnit)
    japi.EXSetEventDamage(0)
    local skillUnit = Tower_ALL[GetUnitUserData(temp)]
    if(nil == skillUnit) then
        return
    end
    SetMagicDamage( skillUnit, defUnit, GetDamage(skillUnit) )
    if(GetUnitState(skillUnit, UNIT_STATE_MANA) >= GetUnitState(skillUnit, UNIT_STATE_MAX_MANA)) then
        return
    elseif(GetUnitState(skillUnit, UNIT_STATE_MAX_MANA) - GetUnitState(skillUnit, UNIT_STATE_MANA) < 13) then
        SetUnitState( skillUnit, UNIT_STATE_MANA, GetUnitState(skillUnit, UNIT_STATE_MAX_MANA) )
    else
        SetUnitState( skillUnit, UNIT_STATE_MANA, GetUnitState(skillUnit, UNIT_STATE_MANA) + 13 )
    end
end