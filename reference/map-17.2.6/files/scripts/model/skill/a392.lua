local japi = require 'jass.japi'

local A392_Timer = {}
local A392_TimeCount = {}
local A392_UnitObj = {}
local A392_SkillLoc = {}

local function GetPoint(unit, tarPos, dis)
    local angle = AngleBetweenPoints(GetUnitLoc(unit), tarPos)
    local loc_x = GetUnitX(unit) + dis * Cos(math.rad(angle))
    local loc_y = GetUnitY(unit) + dis * Sin(math.rad(angle))
    return Location(loc_x, loc_y)
end

local function ShowEff()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A392_Timer)
    if -1 == index then
        DestroyTimer(timer)
        return
    end
    if 6 > A392_TimeCount[index] then
        A392_TimeCount[index] = A392_TimeCount[index] + 1
        local effpath1 = "Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl"
        local effPos = GetPoint(A392_UnitObj[index], A392_SkillLoc[index], A392_TimeCount[index] * 200)
        CreateEffAtLoc(effpath1, effPos, 1, 0.7)
    else
        DestroyTimer(A392_Timer[index])
        A392_Timer[index] = nil
        A392_TimeCount[index] = nil
        A392_UnitObj[index] = nil
        A392_SkillLoc[index] = nil
    end
end

function A392_Action(unit, skillTarLoc)
    local point =  GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local index = GetUnitUserData(unit)
    if 0 >= GetUnitAbilityLevel(unit, GetId('A392')) then return end
    
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T594', 1, 1 ,"q147")
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "shockwave", skillTarLoc )

    if TxShow then
        local timer = CreateTimer()
        TimerStart(timer, 0.1, true, ShowEff)
        local i = AddArrAny(A392_Timer, timer)
        A392_TimeCount[i] = 0
        A392_UnitObj[i] = unit
        A392_SkillLoc[i] = skillTarLoc
    end
    
    local temp = A393_TempArr[index]
    if (GetUnitTypeId(unit) == GetId('H089') or GetUnitTypeId(unit) == GetId('G336')) and temp then
        local unitG = CreateGroup()
        local tarUnit
        local loc
        GroupEnumUnitsInRange(unitG, GetUnitX(temp), GetUnitY(temp), 1200, nil)
        for _ in _loop_() do
            tarUnit = FirstOfGroup(unitG)
            if nil == tarUnit then break end
            GroupRemoveUnit(unitG, tarUnit)
            if (0 < GetUnitState(tarUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(tarUnit, Player(11))) then
                loc = GetUnitLoc(tarUnit)
                break
            end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
        if nil == loc then return end
        A392_Action(temp, loc)

        SetUnitAnimation(temp, "Attack")
        -- IssueImmediateOrder(temp, "clusterrockets")

        -- delayTimeRunFunc(A393_Remove, 2, {unit})
    end
end

function A392_Damage(unit,defUnit) 
    japi.EXSetEventDamage(0)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A392'))

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T595', skillLv, 1 )
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL)) 
    IssueTargetOrder( temp, "slow", defUnit)

    local damage = 1500 + skillLv * 500 + math.floor((0.1 + 0.1 * skillLv) * GetUnitState(unit, UNIT_STATE_MAX_LIFE))
    SetPhyDamage(unit, defUnit, damage)
end