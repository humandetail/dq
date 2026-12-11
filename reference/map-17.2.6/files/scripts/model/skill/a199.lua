local A199_nowNumber = {}
local A199_Timers = {}
local A199_DefUnit = {}
A199_Tar_DefUnit = {}

local function a199_Damage(unit,tarUnit)
    local index = GetUnitUserData(unit)
    local position = GetUnitLoc(tarUnit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local unitG = CreateGroup()
    local level = GetUnitAbilityLevel(unit, GetId('A199'))
    local HeroInt = GetHeroInt(unit, true)
    local defUnit
    local damage
    local temp
    if(6 == level)then
        damage = 1200 + HeroInt * 2
    elseif(5 == level)then
        damage = 1000 + HeroInt * 2
    elseif(4 == level)then
        damage = 800 + HeroInt * 2
    elseif(3 == level)then
        damage = 600 + HeroInt * 2
    elseif(2 == level)then
        damage = 400 + HeroInt * 2
    else
        damage = 200 + HeroInt * 2
    end
    if(Has_A_Item(unit)) then
        damage = damage + HeroInt * 2
    end
    local temp1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T223', 1, 2,"q045")
    SetUnitUserData(temp1, index)
    SetMagicDamagePoint(temp1,0.2,800,loc_x,loc_y,damage)
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T224', 1, 2)
    SetUnitUserData(temp2, index)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            IssueTargetOrder(temp2, "slow", defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    if(true == TxShow) then
        CreateEffAtLoc("T1946.mdx", position, 1,0.5)
    end
end

local function a199_Skill_Loop_End(time)
    local index = IsInTable(time, A199_Timers)
    DestroyTimer(time)
    A199_Timers[index] = nil
    A199_DefUnit[index] = nil
    A199_nowNumber[index] = nil
end

local function a199_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A199_Timers)
    local unit = Tower_ALL[index]
    local defUnit = A199_DefUnit[index]
    a199_Damage(unit,defUnit)
    local Number = A199_nowNumber[index]
    A199_nowNumber[index] = Number + 1
    if (4 <= A199_nowNumber[index]) then 
        a199_Skill_Loop_End(time)
    end
end

function A199_Action(unit,defUnit)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A199_Timers[index]
    local skillTarLoc = GetUnitLoc(unit)
    A199_Tar_DefUnit[index] = defUnit
    if(nil ~= time) then
        a199_Skill_Loop_End(time)
    end
    time = CreateTimer()
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\Undead\\FrostArmor\\FrostArmorTarget.mdl", defUnit, "chest",8)
    end
    a199_Damage(unit,defUnit)
    TimerStart(time, 1.5, true, a199_Skill_Loop)
    A199_Timers[index] = time
    A199_DefUnit[index] = defUnit
    A199_nowNumber[index] = Number
end