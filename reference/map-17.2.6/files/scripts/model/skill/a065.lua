A065_Timer = {}
A065_Count = {}

local function Skill_End( index )
    local unit = Tower_ALL[index]
    local timer = A065_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    local count = A065_Count[index]
    if(nil ~= count and nil ~= unit) then
        local HeroInt = GetHeroInt(unit, false)
        SetHeroInt( unit, HeroInt - count, true )
    end
    A065_Timer[index] = nil
    A065_Count[index] = nil
end

local function Skill_Over(  )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A065_Timer)
    Skill_End(index)
end

function A065_Skill(skillTarLoc)
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    local level = GetUnitAbilityLevel(unit, GetId('A065'))
    local point = GetUnitLoc(unit)

    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)
    
    local tempSkill = "T058"
    if(GetUnitTypeId(unit) == GetId('G022')) then
        tempSkill = "T170"
    end
    
    local defUnit
    local temp
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempSkill, level, 6, 'q013' )
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "drain", defUnit )
        end
    end
    if(nil ~= temp) then
        Skill_End(index)
        local timer = CreateTimer()
        TimerStart(timer, 8, false, Skill_Over)
        A065_Timer[index] = timer
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
end


function A065_Action(realAtker)
    local index = IsInTable(realAtker, Tower_ALL)
    local level = GetUnitAbilityLevel(realAtker, GetId('A065'))
    local addCount = 0
    if(1 == level) then
        addCount = 5
    elseif(2 == level) then
        addCount = 7
    elseif(3 == level) then
        addCount = 10
    elseif(4 == level) then
        addCount = 13
    elseif(5 == level) then
        addCount = 16
    elseif(6 == level) then
        addCount = 20
    end
    if(Has_A_Item(realAtker)) then
        addCount = addCount + 20
    end
    if(nil == A065_Count[index]) then
        A065_Count[index] = 0
    end
    -- 无尽下小兵减半下双倍
    if (1 == Game_Mode) then
        addCount = addCount * 2
    end
    local HeroInt = GetHeroInt(realAtker, false)
    SetHeroInt( realAtker, HeroInt + addCount, true )
    A065_Count[index] = A065_Count[index] + addCount
end