local A166_DefUnit = {}
local A166_SkillId_Arr = {}
local A166_Timers = {}
local A166_Unit = {}
local effName
--local A166_TarNumber = {}

--一些被封禁的被动 还不完全需要补充
local defUnit_Skill_Arr = {
    "N524",
    "T017",
    "N533",
    "N535",
    "N579",
    "N536",
    "N525"
}

function A166_Action(unit,defUnit)
    local index = IsInTable(defUnit, A166_DefUnit)
    if(-1 == index)then
        index = AddArrAny(A166_DefUnit,defUnit)
    end
    local timer = A166_Timers[index]
    if(timer ~= nil) then
        A166_time_end(index)
    end
    timer = CreateTimer()
    local time = 10
    local skillLv = GetUnitAbilityLevel(unit, GetId('A166'))
    A166_Timers[index] = timer
    A166_DefUnit[index] = defUnit
    --A166_TarNumber[index] = time
    A166_Unit[index] = unit
    TimerStart(timer, time, true, A166_time_over)
    --TimerStart(timer, 1, true, A166_time_loop)
    effName = "Abilities\\Spells\\Other\\Doom\\DoomTarget.mdl"
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G061')) then
        effName = "GaoDa_Doom.mdx"
    end
    CreateEffByUnit(effName, defUnit, "origin", time)
    if(2 ~= Game_Mode and Has_A_Item(unit)) then
        UnitAddAbility(defUnit,GetId("T176"))
        UnitMakeAbilityPermanent( defUnit, true, GetId("T176") )
        local mon_Skill_Arr = {}
        for i, v in pairs(defUnit_Skill_Arr) do
            if(GetUnitAbilityLevel(defUnit, GetId(v)) > 0) then
                UnitRemoveAbility( defUnit, GetId(v))
                AddArrAny(mon_Skill_Arr,v)
            end
        end

        if(mon_Skill_Arr ~= {}) then
            A166_SkillId_Arr[index] = mon_Skill_Arr
        end
    end   
end

--[[ function A166_time_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A166_Timers)
    local unit = A166_Unit[index]
    local defUnit = A166_DefUnit[index]

    --伤害函数
    DisplayTextToForce(GetPlayersAll(), "轮回")
    A166_TarNumber[index] = A166_TarNumber[index] - 1
    if(A166_TarNumber[index] <= 0) then
        A166_time_end(index)
    end
end ]]

function A166_time_over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A166_Timers)
    A166_time_end(index)
end 

function A166_time_end(index)
    local unit = A166_Unit[index]
    local defUnit = A166_DefUnit[index]
    local timer = A166_Timers[index]
    local mon_Skill_Arr = {}
    mon_Skill_Arr = A166_SkillId_Arr[index]
    DestroyTimer(timer)
    UnitRemoveAbility(defUnit,GetId("T176"))
    if (mon_Skill_Arr ~= nil and mon_Skill_Arr ~= {} and nil ~= defUnit and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        for i, v in pairs(mon_Skill_Arr) do
            UnitAddAbility(defUnit,GetId(v))
            UnitMakeAbilityPermanent( defUnit, true, GetId(v) ) 
        end
    end
    A166_Timers[index] = nil
    A166_DefUnit[index] = nil
    --A166_TarNumber[index] =  nil
    A166_Unit[index] = nil
    A166_SkillId_Arr[index] = nil
end
