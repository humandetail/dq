local A324_nowNumber = {}
local A324_Timers = {}
local A324_DefUnit = {}

local function A324_Damage(unit)
    local index = GetUnitUserData(unit)
    local position = GetUnitLoc(unit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local level = GetUnitAbilityLevel(unit, GetId('A324'))
    local damage = level * 300 + 100
    SetMagicDamagePoint(unit, 0, 500, loc_x, loc_y, damage)

    if(GetUnitTypeId(unit) == GetId('G274')) then
        if(true == TxShow) then
           -- CreateEffAtLoc("Hero_SandKing_N5S_R_storm.mdl", position, 0.1, 3) 
            local tempAAA = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'A324', 1, 1,"q198")
        end
    else

        if(true == TxShow) then
            CreateEffAtLoc("Objects\\Spawnmodels\\Undead\\ImpaleTargetDust\\ImpaleTargetDust.mdl", position, 1, 3) 
            for i = 1, 8, 1 do
                CreateEffAtLoc("Objects\\Spawnmodels\\Undead\\ImpaleTargetDust\\ImpaleTargetDust.mdl", PolarProjectionBJ(position, 300, i*45), 1, 3) 
            end
        end
    end
end

local function A324_Skill_Loop_End(time)
    local index = IsInTable(time, A324_Timers)
    DestroyTimer(time)
    A324_Timers[index] = nil
    A324_nowNumber[index] = nil
end

local function A324_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A324_Timers)
    local unit = Tower_ALL[index]
    A324_Damage(unit)
    local Number = A324_nowNumber[index]
    A324_nowNumber[index] = Number + 1
    if (6 <= A324_nowNumber[index]) then 
        A324_Skill_Loop_End(time)
    end
end

function A324_Action(unit)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A324_Timers[index]
    if(nil ~= time) then
        A324_Skill_Loop_End(time)
    end
    time = CreateTimer()
    A324_Damage(unit)
    TimerStart(time, 1, true, A324_Skill_Loop)
    A324_Timers[index] = time
    A324_nowNumber[index] = Number
end