local A323_UnitArr = {}
local A323_TimerUp = {}
local A323_Number = {} 
local A323_DefUnit = {}

local A323_Timers = {}
local A323_Own = {}
local A323_Point = {}

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A323_TimerUp)
    local unitArray = A323_UnitArr[index]
    local speed = 20
    local unit
    A323_Number[index] = A323_Number[index] + 1
    if (A323_Number[index] >= 31 and A323_Number[index] < 60) then
        speed = -speed
    elseif(A323_Number[index] >= 60) then
        for i = 1, #unitArray, 1 do 
            unit = unitArray[i]
            if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
                PauseUnit( unit, false )
                UnitRemoveAbility( unit, GetId("T212"))
                SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
            end
            if(nil ~= unit) then
                A323_DefUnit[IsInTable(unit, A323_DefUnit)] = nil
            end
        end
        DestroyTimer(timer)
        A323_TimerUp[index] = nil
        A323_Number[index] = nil
        A323_UnitArr[index] = nil
        return
    end
    for j = 1, #unitArray, 1 do 
        unit = unitArray[j]
        if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
        end
    end
end

local function A323_Skill_Point(unit,skillTarLoc)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local unitG = CreateGroup()
    local unitArray= {}
    local damage = GetUnitAbilityLevel(unit, GetId('A323')) * (GetHeroStr(unit, true) * 2 + 100)
    SetMagicDamagePoint(unit, 0, 400, loc_x, loc_y, damage)
    local tempname = "q099"
    if(GetUnitTypeId(unit) == GetId('G274')) then
        tempname = "q199"
        CreateEffAtLoc("Abilities\\Spells\\Undead\\Impale\\ImpaleMissTarget.mdl", skillTarLoc, 1, 1.5) 
        CreateEffAtLoc("Hero_SandKing_N5S_E_misslie.mdl", skillTarLoc, 1, 2) 
    else
        CreateEffAtLoc("Abilities\\Spells\\Undead\\Impale\\ImpaleMissTarget.mdl", skillTarLoc, 1, 1.5) 
        CreateEffAtLoc("Abilities\\Spells\\Undead\\Impale\\ImpaleHitTarget.mdl", skillTarLoc, 1, 1.5)    
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'A323', 1, 1, tempname )
    SetUnitVertexColor(temp, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    if(unitG ~= nil)then
        local unit
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            if (nil == unit) then break end
            GroupRemoveUnit(unitG, unit)
            if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and -1 == IsInTable(unit, A323_DefUnit)) then
                PauseUnit( unit, true )
                UnitAddAbility(unit,GetId("T212"))
                UnitAddAbility(unit,GetId('Arav'))
                UnitRemoveAbility(unit,GetId('Arav'))
                AddArrAny(unitArray,unit)
                AddArrAny(A323_DefUnit,unit)
            end
        end
        GroupClear(unitG)
        if(0 < #unitArray) then
            local timer = CreateTimer()
            TimerStart(timer, 0.017, true, time_rate)
            local index = AddArrAny(A323_TimerUp, timer)
            A323_TimerUp[index] = timer
            A323_Number[index] = 0
            A323_UnitArr[index] = unitArray
        end
    end
    DestroyGroup(unitG)
end

local function A323_Skill_Loop_End(index)
    local timer = A323_Timers[index]
    DestroyTimer(timer)
    A323_Timers[index] = nil
    A323_Own[index] = nil
    A323_Point[index] = nil
end

local function A323_Strike_fly()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A323_Timers)
    local unit = A323_Own[index]
    local skillTarLoc = A323_Point[index]
    A323_Skill_Point(unit,skillTarLoc)
    A323_Skill_Loop_End(index)
end

function A323_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local timer = A323_Timers[index]
    if(nil ~= timer) then
        A323_Skill_Loop_End(index)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.5, false, A323_Strike_fly)
    A323_Timers[index] = timer
    A323_Own[index] = unit
    A323_Point[index] = skillTarLoc
    if(GetUnitTypeId(unit) == GetId('G274')) then
        CreateEffAtLoc("Hero_SandKing_N5S_L_target.mdl", skillTarLoc, 2, 4) 
        CreateEffAtLoc("Hero_SandKing_N5S_L_target.mdl", skillTarLoc, 2, 4) 
        CreateEffAtLoc("Hero_SandKing_N5S_L_target.mdl", skillTarLoc, 2, 4) 
    else
        CreateEffAtLoc("Objects\\Spawnmodels\\Undead\\ImpaleTargetDust\\ImpaleTargetDust.mdl", skillTarLoc, 2, 2) 
    end
end