local A194_Times = {}

local function A194_Skill_End()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A194_Times)
    local unit = Tower_ALL[index]
    DestroyTimer(timer)
    A194_Times[index] = nil
    if(GetUnitTypeId(unit) == GetId('G071')) then
        UnitRemoveAbility( unit, GetId('T256'))
        UnitRemoveAbility( unit, GetId('T258'))
        UnitRemoveAbility( unit, GetId('T215'))
    else
        UnitRemoveAbility( unit, GetId('T215'))
    end
    Change_Skill_Lv(unit)
end

function A194_Action(unit)
    local index = GetUnitUserData(unit)
    local timer = A194_Times[index]
    local skillLv = GetUnitAbilityLevel(unit, GetId('A194'))
    local timeDur
    -- local atk = GetUnitState(skillUnit, ConvertUnitState(0x12)) + GetUnitState(skillUnit, ConvertUnitState(0x13))
    if(skillLv == 6) then
        timeDur = 20
    elseif(skillLv == 5) then
        timeDur = 19
    elseif(skillLv == 4) then
        timeDur = 18
    elseif(skillLv == 3) then
        timeDur = 17
    elseif(skillLv == 2) then
        timeDur = 16
    else
        timeDur = 15
    end
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, timeDur, false, A194_Skill_End)
    A194_Times[index] = timer
    if(GetUnitTypeId(unit) == GetId('G071')) then
        UnitAddAbility(unit, GetId("T256"))
        UnitMakeAbilityPermanent(unit, true, GetId("T256"))
        UnitAddAbility(unit, GetId("T258"))
        UnitMakeAbilityPermanent(unit, true, GetId("T258"))
    else
        UnitAddAbility(unit, GetId("T215"))
        UnitMakeAbilityPermanent(unit, true, GetId("T215"))
    end
    Change_Skill_Lv(unit)
end

function IsYeMoNightBuff(unit)
    if(GetUnitAbilityLevel(unit, GetId('T214')) > 0 or GetUnitAbilityLevel(unit, GetId('T215')) > 0) then
        return true
    end
    if(GetUnitAbilityLevel(unit, GetId('T255')) > 0 or GetUnitAbilityLevel(unit, GetId('T256')) > 0) then
        return true
    end
    return false
end
