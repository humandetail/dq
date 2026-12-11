local A234_nowNumber = {}
local A234_Timers = {}
local A234_SkillTarLoc = {}

local function a234_Damage(unit,position)
    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local unitG = CreateGroup()
    local level = GetUnitAbilityLevel(unit, GetId('A234'))
    local defUnit
    local damage
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T404', 1, 1 )
    SetUnitUserData(temp, index)
    if(6 == level)then
        damage = 1200
    elseif(5 == level)then
        damage = 1000
    elseif(4 == level)then
        damage = 800
    elseif(3 == level)then
        damage = 600
    elseif(2 == level)then
        damage = 400
    else
        damage = 200
    end
    SetMagicDamagePoint(unit,0,600,loc_x,loc_y,damage)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            IssueTargetOrder( temp, "ensnare", defUnit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

local function a234_Skill_Loop_End(time)
    local index = IsInTable(time, A234_Timers)
    DestroyTimer(time)
    A234_Timers[index] = nil
    A234_SkillTarLoc[index] = nil
    A234_nowNumber[index] = nil
end

local function a234_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A234_Timers)
    local unit = Tower_ALL[index]
    local skillTarLoc = A234_SkillTarLoc[index]
    a234_Damage(unit,skillTarLoc)
    local Number = A234_nowNumber[index]
    A234_nowNumber[index] = Number + 1
    if (7 <= A234_nowNumber[index]) then 
        a234_Skill_Loop_End(time)
    end
end

function A234_Action(unit,skillTarLoc)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A234_Timers[index]
    if(nil ~= time) then
        a234_Skill_Loop_End(time)
    end
    for i = 1, 18, 1 do
        loc_x = GetLocationX(skillTarLoc) + 600 * Cos(math.rad(i*20))
        loc_y = GetLocationY(skillTarLoc) + 600 * Sin(math.rad(i*20))
        pointNext = Location(loc_x,loc_y)
        CreateEffAtLoc("Abilities\\Spells\\Undead\\Graveyard\\GraveMarker.mdl", pointNext, 7,1.5) 
    end
    time = CreateTimer()
    a234_Damage(unit,skillTarLoc)
    TimerStart(time, 1, true, a234_Skill_Loop)
    A234_Timers[index] = time
    A234_SkillTarLoc[index] = skillTarLoc
    A234_nowNumber[index] = Number
end