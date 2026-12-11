local japi = require "jass.japi"
local A197_Timer1 = {}
local A197_Timer2 = {}
local A197_TarLoc = {}

local function A197_Timer2_End(time2)
    local index = IsInTable(time2, A197_Timer2)
    DestroyTimer(time2)
    A197_Timer2[index] = nil
    A197_TarLoc[index] = nil
end

local function A197_Timer1_End(time1)
    local index = IsInTable(time1, A197_Timer1)
    DestroyTimer(time1)
    A197_Timer1[index] = nil
end

local function a197_launch2()
    -- DisplayTextToForce(GetPlayersAll(), "紫苑爆发")
    local time2 = GetExpiredTimer()
    local index = IsInTable(time2, A197_Timer2)
    local unit = Tower_ALL[index]
    local position = A197_TarLoc[index]
    if(true == TxShow and (GetUnitTypeId(unit) == GetId('G080') or GetUnitTypeId(unit) == GetId('H051'))) then
        local eff = CreateEffAtLoc("Abilities\\Spells\\Other\\Volcano\\VolcanoMissile.mdl", position, 0.5,2)
        japi.EXSetEffectZ(eff,-150)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G111'))then
        CreateEffAtLoc("DQ_feijipf_C3.MDX", position, 2,1)
        CreateEffAtLoc("DQ_feijipf_C4.MDX", position, 0.5,2)
    end
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local unitG = CreateGroup()
    local defUnit
    local temp
    local level = GetUnitAbilityLevel(unit, GetId('A197'))
    local damage
    if(level == 6)then
        damage = 5000
    elseif(level == 5)then
        damage = 4500
    elseif(level == 4)then
        damage = 4000
    elseif(level == 3)then
        damage = 3500
    elseif(level == 2)then
        damage = 3000
    else
        damage = 2500
    end
    SetRealDamagePoint( unit,0.8,600,loc_x,loc_y,damage )
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11)) ) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T219', 1, 2)
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "slow", defUnit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    A197_Timer2_End(time2)
end

local function a197_launch1()
    -- DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..damage)
    local time1 = GetExpiredTimer()
    local index = IsInTable(time1, A197_Timer1)
    local unit = Tower_ALL[index]
    local position = A197_TarLoc[index]
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G080'))then
        local eff = CreateEffAtLoc("jijie.mdx", position, 2,1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H051'))then
        local eff = CreateEffAtLoc("calldown_4.mdx", position, 2,1.5)
    end
    if(true == TxShow and (GetUnitTypeId(unit) == GetId('G080') or GetUnitTypeId(unit) == GetId('H051')))then
        CreateEffAtLoc("calldown_flydown.mdx", position, 2,1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G111'))then
        CreateEffAtLoc("DQ_feijipf_C3.MDX", position, 2,1)
    end
    if(true == TxShow and (GetUnitTypeId(unit) == GetId('G080') or GetUnitTypeId(unit) == GetId('H051'))) then
        local eff = CreateEffAtLoc("Abilities\\Spells\\Other\\Volcano\\VolcanoMissile.mdl", position, 0.5,2)
        japi.EXSetEffectZ(eff,-150)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G111'))then
        CreateEffAtLoc("DQ_feijipf_C4.MDX", position, 0.5,2)
    end
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local unitG = CreateGroup()
    local defUnit
    local temp
    local level = GetUnitAbilityLevel(unit, GetId('A197'))
    local damage
    if(level == 6)then
        damage = 4000
    elseif(level == 5)then
        damage = 3500
    elseif(level == 4)then
        damage = 3000
    elseif(level == 3)then
        damage = 2500
    elseif(level == 2)then
        damage = 2000
    else
        damage = 1500
    end
    SetRealDamagePoint( unit,0.8,600,loc_x,loc_y,damage )
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11)) ) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T218', 1, 2)
            SetUnitUserData(temp, index)
            IssueTargetOrder( temp, "slow", defUnit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
    A197_Timer1_End(time1) 
end

function A197_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local time1 = A197_Timer1[index]
    local time2 = A197_Timer2[index]
    if(nil ~= time1) then
        A197_Timer1_End(time1)
    end
    if(nil ~= time2) then
        A197_Timer2_End(time2)
    end
    time1 = CreateTimer()
    time2 = CreateTimer()
    if(true == TxShow)then
        CreateEffAtLoc("calldown_flyup.mdx", point, 1,1)
    end
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G080'))then
        CreateEffAtLoc("jijie.mdx", skillTarLoc, 2,1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G111'))then
        CreateEffAtLoc("DQ_feijipf_C_FX.mdx", skillTarLoc, 2,1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H051'))then
        CreateEffAtLoc("calldown_4.mdx", skillTarLoc, 2,1.5)
    end
    TimerStart(time1, 2, false, a197_launch1)
    TimerStart(time2, 4, false, a197_launch2)
    A197_Timer1[index] = time1
    A197_Timer2[index] = time2
    A197_TarLoc[index] = skillTarLoc
end