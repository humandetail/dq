local A322_Number_1 = {}
local A322_Timers_1 = {}
local A322_Point_1 = {}
local A322_Damage_1 = {}

local A322_Number_2 = {}
local A322_Timers_2 = {}
local A322_Point_2 = {}
local A322_Damage_2 = {}

local function A322_Damage(unit,point,damage)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)
    local Enemy = 0
    local mon
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then 
            Enemy = Enemy + 1
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if Enemy > 0 then
        SetMagicDamagePoint(unit,0,300,loc_x,loc_y,damage/Enemy)
    end
end

local function A322_Skill_Loop_End_1(index)
    local timer = A322_Timers_1[index]
    DestroyTimer(timer)
    A322_Number_1[index] = nil
    A322_Timers_1[index] = nil
    A322_Point_1[index] = nil
    A322_Damage_1[index] = nil
end

local function A322_Skill_Loop_1()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A322_Timers_1)
    local unit = Tower_ALL[index]
    local point = A322_Point_1[index]
    A322_Damage(unit,point,A322_Damage_1[index])
    A322_Number_1[index] = A322_Number_1[index] + 1
    if (20 < A322_Number_1[index]) then 
        A322_Skill_Loop_End_1(index)
    end
end

local function A322_Skill_Loop_End_2(index)
    local timer = A322_Timers_2[index]
    DestroyTimer(timer)
    A322_Number_2[index] = nil
    A322_Timers_2[index] = nil
    A322_Point_2[index] = nil
    A322_Damage_2[index] = nil
end

local function A322_Skill_Loop_2()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A322_Timers_2)
    local unit = Tower_ALL[index]
    local point = A322_Point_2[index]
    A322_Damage(unit,point,A322_Damage_2[index])
    A322_Number_2[index] = A322_Number_2[index] + 1
    if (20 < A322_Number_2[index]) then 
        A322_Skill_Loop_End_2(index)
    end
end

function A322_Action(unit,skillTarLoc,type)
    local index = GetUnitUserData(unit)
    local number = 0
    local timer
    local level = GetUnitAbilityLevel(unit, GetId('A322'))
    local HeroInt = GetHeroInt(unit, true)
    local damage = (HeroInt * 7 + 2000) * level * 0.05
    if 1 == type then
        timer = A322_Timers_1[index]
        if nil ~= timer then
            A322_Skill_Loop_End_1(index)
        end
        timer = CreateTimer()
        TimerStart(timer, 0.1, true, A322_Skill_Loop_1)
        A322_Timers_1[index] = timer
        A322_Number_1[index] = number
        A322_Point_1[index] = skillTarLoc
        A322_Damage_1[index] = damage
    else
        timer = A322_Timers_2[index]
        if nil ~= timer then
            A322_Skill_Loop_End_2(index)
        end
        timer = CreateTimer()
        TimerStart(timer, 0.1, true, A322_Skill_Loop_2)
        A322_Timers_2[index] = timer
        A322_Number_2[index] = number
        A322_Point_2[index] = skillTarLoc
        A322_Damage_2[index] = damage
    end
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G117')) then
            CreateEffAtLoc('kanglongzhen.mdx',skillTarLoc,4,2)
        else
            CreateEffAtLoc('divinewrathtarget.mdx',skillTarLoc,0.1,1.7)
        end
    end
end

function A322_AAA(unit,skillTarLoc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(unit), GetUnitY(unit), 700, null)
    local mon
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then 
            A322_Action(unit,GetUnitLoc(mon),2)
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end