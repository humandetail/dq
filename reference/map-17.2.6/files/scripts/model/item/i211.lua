I211_Timers = {}
I211_Loc = {}
I211_Unit = {}


local function I324_End(unit)
    if nil ~= unit then
        UnitRemoveAbility( unit, GetId('I327') )
    end
end

local function I325_End(unit, Agi)
    if nil ~= unit then
        UnitRemoveAbility( unit, GetId('I328') )
        UnitRemoveAbility( unit, GetId('I330') )
        SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) - Agi)
    end
end


local function I326_End(unit)
    if nil ~= unit then
        UnitRemoveAbility( unit, GetId('I329') )
    end
end


function I211_Action(unit, skillTarLoc, skillID)
    skillID = skillID or nil
    local skillunit = GetTriggerUnit()
    local index = IsInTable(skillunit, I211_Unit)
    if(-1 == index) then
        index = AddArrAny(I211_Unit, skillunit)
    end
    local skillLoc = I211_Loc[index]
    if(nil ~= skillLoc) then
        RemoveLocation(skillLoc)
    end
    I211_Loc[index] = skillTarLoc
    local timer = I211_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, false, I211_time_end)
    I211_Timers[index] = timer
    --刀圈秋季本 传送大师
    Mall_ActivityTask_Update_Autumn(GetOwningPlayer(unit),2,1)
    --刀圈春季战令 诗和远方
    Mall_ActivityTask_Update_Spring(GetOwningPlayer(unit),5,1)
    if GetId('I324') == skillID then
        UnitAddAbility(unit, GetId("I327"))
        CreateEffAtLoc("I324.mdx", skillTarLoc, 1, 1.3)
        delayTimeRunFunc(I324_End, 5, {unit})
    elseif GetId('I325') == skillID then
        local Agi = GetHeroAgi(unit, true) * 2
        if nil == Agi then Agi = 0 end
        SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + Agi)
        CreateEffAtLoc("I325.mdx", skillTarLoc, 1, 1.3)
        UnitAddAbility(unit, GetId("I328"))
        UnitAddAbility(unit, GetId("I330"))
        delayTimeRunFunc(I325_End, 5, {unit, Agi})
    elseif GetId('I326') == skillID then
        UnitAddAbility(unit, GetId("I329"))
        delayTimeRunFunc(I326_End, 5, {unit})
        CreateEffAtLoc("I326.mdx", skillTarLoc, 1, 1.3)
    end
end

function I211_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, I211_Timers)
    local skillLoc = I211_Loc[index]
    local skillunit = I211_Unit[index]
    if(nil == skillunit) then
        DestroyTimer(timer)
        return
    end
    SetUnitPositionLoc(skillunit, skillLoc)
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", skillunit, "origin", 1.0)
    end
        DestroyTimer(timer)
    I211_Timers[index] = nil
    I211_Loc[index] = nil
    I211_Unit[index] = nil
end