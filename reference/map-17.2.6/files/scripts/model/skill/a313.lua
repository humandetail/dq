local A313_nowNumber = {}
local A313_Timers = {}

local function A313_Damage(unit)
    local index = GetUnitUserData(unit)
    local position = GetUnitLoc(unit)
    local loc_x = GetLocationX(position)
    local loc_y = GetLocationY(position)
    local level = GetUnitAbilityLevel(unit, GetId('A313'))
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local HeroAgi = GetHeroAgi(unit, true)
    local defUnit
    local damage = GetUnitAbilityLevel(unit, GetId('A311')) * HeroAgi * 0.5 + atk
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            if(true == TxShow and GetUnitTypeId(unit) == GetId('G109')) then
                CreateEffByUnit("Hero_StealthAssassin_N1S_K_Target.mdx", defUnit, "chest", 0.1)
            elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H070')) then
                CreateEffByUnit("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", defUnit, "chest", 0.1)
            end
            SetPhyDamage(unit,defUnit,damage)
            Item_Attack_Action(unit, defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

local function A313_Skill_Loop_End(time)
    local index = IsInTable(time, A313_Timers)
    local unit = Tower_ALL[index]
    A312_SetAClolor(unit)
    SetUnitTimeScale(unit, 1)
    DestroyTimer(time)
    A313_Timers[index] = nil
    A313_nowNumber[index] = nil
end

local function A313_Skill_Loop()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A313_Timers)
    local unit = Tower_ALL[index]
    A313_Damage(unit)
    local Number = A313_nowNumber[index]
    local frequency = GetUnitAbilityLevel(unit, GetId('A313')) + 1
    A313_nowNumber[index] = Number + 1
    if (frequency <= A313_nowNumber[index]) then 
        A313_Skill_Loop_End(time)
    end
end

function A313_Action(unit)
    local Number = 0
    local index = GetUnitUserData(unit)
    local time = A313_Timers[index]
    local skillTarLoc = GetUnitLoc(unit)
    if(nil ~= time) then
        A313_Skill_Loop_End(time)
    end
    SetUnitTimeScale(unit, 0)
    local frequency = GetUnitAbilityLevel(unit, GetId('A313'))  + 1
    time = CreateTimer()
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G109')) then
        CreateEffAtLoc("Hero_StealthAssassin_N1S_C_Target.mdx", skillTarLoc, frequency, 2.2)
        CreateEffAtLoc("Hero_StealthAssassin_N1S_C_Target.mdx", skillTarLoc, frequency, 2.2)
        CreateEffAtLoc("Hero_StealthAssassin_N1S_C_Target.mdx", skillTarLoc, frequency, 2.2)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H070')) then
        CreateEffAtLoc("Abilities\\Spells\\Human\\CloudOfFog\\CloudOfFog.mdl", skillTarLoc, frequency, 2.2)
        CreateEffAtLoc("Abilities\\Spells\\Human\\CloudOfFog\\CloudOfFog.mdl", skillTarLoc, frequency, 2.2)
        CreateEffAtLoc("Abilities\\Spells\\Human\\CloudOfFog\\CloudOfFog.mdl", skillTarLoc, frequency, 2.2)
    end
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(0))
    A313_Damage(unit)
    TimerStart(time, 1, true, A313_Skill_Loop)
    A313_Timers[index] = time
    A313_nowNumber[index] = Number
end