local japi = require 'jass.japi'
A073_Number = {}
function A073_Action( unit,defUnit)
    local A073_DefUnits = {}
    local Index = IsInTable(unit, Tower_ALL)
    A073_Number[Index] = 0
    if(Has_A_Item(unit)) then
        AddArrAny(A073_DefUnits,unit)
        A073_Eff_Unit(defUnit,A073_DefUnits)
    else
        local point =  GetUnitLoc(unit)
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T067', 1, 1 ,"q016")
        SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
        IssueTargetOrder( temp, "chainlightning", defUnit) 
    end
--[[     local sound = Play_Sound_By_Unit("laser.wav", unit, 1)
    SetSoundVolume(sound, PercentToInt(35, 127)) ]]
    --Play_Sound("laser.wav",1)
end

function A073_Eff_Unit(Unit,A073_DefUnits)
    AddArrAny(A073_DefUnits,Unit)
    local Index = IsInTable(A073_DefUnits[1], Tower_ALL)
    A073_Number[Index] = A073_Number[Index] + 1
    local loc_x = GetUnitX(Unit)
    local loc_y = GetUnitY(Unit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    local defUnit 
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        --周围没单位了 或者 已经激光了50个
        if ((nil == defUnit) or A073_Number[Index] >= 50 ) then 
            GroupClear(unitG)
            DestroyGroup(unitG)
            A073_AAA(A073_DefUnits)
            break 
        elseif (IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE) and -1 == IsInTable(defUnit, A073_DefUnits)) then
            GroupClear(unitG)
            DestroyGroup(unitG)
            A073_Eff_Unit(defUnit,A073_DefUnits)
            break
        end
        GroupRemoveUnit(unitG, defUnit)
    end
end

function A073_AAA(A073_DefUnits)
    local unit
    local defUnit
    local point
    local temp
    local tempDef
    for i = 1, #A073_DefUnits - 1, 1 do
        unit = A073_DefUnits[i]
        defUnit = A073_DefUnits[i+1]
        point = GetUnitLoc(unit)
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(A073_DefUnits[1]), point, 0, 'T067', 1, 1,"q016") 
        SetUnitUserData(temp, IsInTable(A073_DefUnits[1], Tower_ALL))
        SetUnitFlyHeight(temp ,GetUnitFlyHeight(unit) + 200,GetUnitFlyHeight(unit) + 200) 
        IssueTargetOrder( temp, "chainlightning",defUnit)
    end
end

function  A073_Damage(Unit,defUnit)
    japi.EXSetEventDamage(0)
    local HeroInt = GetHeroInt(Unit, true)
    local skillLv = GetUnitAbilityLevel(Unit, GetId('A073'))
    local damage = (8 + skillLv * 2) * HeroInt
--[[     if(Has_A_Item(Unit)) then
        damage = damage*2
    end ]]
    --SetRealDamage(Unit, defUnit, damage)
    SetMagicDamage( Unit, defUnit, damage )
    --DisplayTextToForce(GetPlayersAll(), "换前"..GetUnitFlyHeight(temp)) 
end

