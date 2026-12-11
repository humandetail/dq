local japi = require 'jass.japi'
local A080_UnitArr = {}
local A080_TimerUp = {}
local A080_Number = {} 
local A080_DefUnit = {}  --飞在空中的敌人们
local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A080_TimerUp)
    local unitArray = A080_UnitArr[index]
    local speed = 20
    local unit
    A080_Number[index] = A080_Number[index] + 1
    if (A080_Number[index] >= 41 and A080_Number[index] < 80) then
        speed = -speed
    elseif(A080_Number[index] >= 80) then
        for i = 1, #unitArray, 1 do 
            unit = unitArray[i]
            if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
                PauseUnit( unit, false )
                UnitRemoveAbility( unit, GetId("T212"))
                SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
            end
            if(nil ~= unit) then
                A080_DefUnit[IsInTable(unit, A080_DefUnit)] = nil
            end
        end
        DestroyTimer(timer)
        A080_TimerUp[index] = nil
        A080_Number[index] = nil
        A080_UnitArr[index] = nil
        return
    end
    
    for j = 1, #unitArray, 1 do 
        unit = unitArray[j]
        if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
        end
    end
end

function A080_Action(unit,skillTarLoc)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    local unitArray= {}
    local Range = 350
    local skillLv = GetUnitAbilityLevel(unit, GetId('A080'))
    SetMagicDamagePoint( unit,0,Range,loc_x,loc_y,300 * skillLv )
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, Range, null)
    if(unitG ~= nil)then
        local unit
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            if (nil == unit) then break end
            GroupRemoveUnit(unitG, unit)
            if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and -1 == IsInTable(unit, A080_DefUnit)) then
                PauseUnit( unit, true )
                UnitAddAbility(unit,GetId("T212"))
                UnitAddAbility(unit,GetId('Arav'))
                UnitRemoveAbility(unit,GetId('Arav'))
                AddArrAny(unitArray,unit)
                AddArrAny(A080_DefUnit,unit)
            end
        end
        if(0 < #unitArray) then
            local timer = CreateTimer()
            TimerStart(timer, 0.02, true, time_rate)
            local index = AddArrAny(A080_TimerUp, timer)
            A080_TimerUp[index] = timer
            A080_Number[index] = 0
            A080_UnitArr[index] = unitArray
        end
        GroupClear(unitG)
    end
    DestroyGroup(unitG)
    --local eff = CreateEffAtLoc("AZ_Coco_E1_Gather.MDX", skillTarLoc,1,1)
    --japi.EXSetEffectSpeed(eff,3)
    local effName = "ShuiDaoEffDef.MDX"
    if(GetUnitTypeId(unit) == GetId('G042')) then
        effName = "AZ_Coco_E2_Blast.MDX"
    end
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G090')) then
            CreateEffAtLoc("AZ_CocoChristmas_E.MDX", skillTarLoc,0.1,1.3)
            CreateEffAtLoc("AZ_CocoChristmas_E1_Gather.MDX", skillTarLoc,1,1.3)
        else
            local eff1 = CreateEffAtLoc(effName, skillTarLoc,1,1.2)
            japi.EXSetEffectSpeed(eff1,2)
        end
    end
    --下面是皮肤特效
--[[     local eff = CreateEffAtLoc("AZ_Coco_E1_Gather.MDX", skillTarLoc,1,1)
    japi.EXSetEffectSpeed(eff,3)
    local eff1 = CreateEffAtLoc("AZ_Coco_E2_Blast.MDX", skillTarLoc,1,1)
    japi.EXSetEffectSpeed(eff1,3) ]]
end

