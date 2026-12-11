local A233_nowNumber = {}
local A233_Timers = {}
local A233_SkillTarLoc = {}

local function a233_Damage(unit,position)
    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local level = GetUnitAbilityLevel(unit, GetId('A233'))
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local damage
    if(6 == level)then
        damage = 1200 + atk * 3
    elseif(5 == level)then
        damage = 1000 + atk * 2.5
    elseif(4 == level)then
        damage = 800 + atk * 2
    elseif(3 == level)then
        damage = 600 + atk * 1.5
    elseif(2 == level)then
        damage = 400 + atk * 1
    else
        damage = 200 + atk * 0.5
    end
    SetMagicDamagePoint(unit,0,600,loc_x,loc_y,damage)
end

local function a233_Skill_Loop_End(time)
    local index = IsInTable(time, A233_Timers)
    DestroyTimer(time)
    A233_Timers[index] = nil
    A233_SkillTarLoc[index] = nil
    A233_nowNumber[index] = nil
end

local function a233_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A233_Timers)
    local unit = Tower_ALL[index]
    local skillTarLoc = A233_SkillTarLoc[index]
    a233_Damage(unit,skillTarLoc)
    local Number = A233_nowNumber[index]
    A233_nowNumber[index] = Number + 1
    if (5 <= A233_nowNumber[index]) then 
        a233_Skill_Loop_End(time)
    end
end

function A233_Action(unit,skillTarLoc)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A233_Timers[index]
    if(nil ~= time) then
        a233_Skill_Loop_End(time)
    end
    time = CreateTimer()
    a233_Damage(unit,skillTarLoc)
    TimerStart(time, 1, true, a233_Skill_Loop)
    A233_Timers[index] = time
    A233_SkillTarLoc[index] = skillTarLoc
    A233_nowNumber[index] = Number

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T403', GetUnitAbilityLevel(unit, GetId('A233')), 5)
    -- 给一个标记  index值是技能施放者
    SetUnitUserData(temp, index)  
    -- 马甲对目标施法
    IssuePointOrderLoc( temp, "rainoffire", skillTarLoc)
end