local A299_TimerUp = {}
local A299_Number = {} 
local A299_DefUnit = {}
local A299_UnitIndex = {}

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A299_TimerUp)
    local speed = 20
    local unit = A299_DefUnit[index]
    A299_Number[index] = A299_Number[index] + 1
    if (A299_Number[index] >= 41 and A299_Number[index] < 80) then
        speed = -speed
    elseif(A299_Number[index] >= 80) then
        if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            PauseUnit( unit, false )
            UnitRemoveAbility( unit, GetId("T212"))
            SetUnitFlyHeight( unit, GetUnitDefaultFlyHeight(unit), 0.00 )
            --落地秒杀逻辑
            local realAtker = Tower_ALL[A299_UnitIndex[index]]
            local thunderLv = GetUnitAbilityLevel(realAtker, GetId('A286')) + 2
            if GetUnitState(unit, UNIT_STATE_LIFE) < GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.01 * thunderLv then
                UnitKillUnit(realAtker, unit)
            end
        end 
        DestroyTimer(timer)
        A299_TimerUp[index] = nil
        A299_Number[index] = nil
        A299_DefUnit[index] = nil
        A299_UnitIndex[index] = nil
        return
    end
    if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
        SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
    end
end

function A299_Damage(realAtker, defUnit)
    local iceLv = GetUnitAbilityLevel(realAtker, GetId('A285')) 
    local damage = 2000 + 900 * iceLv
    SetMagicDamage( realAtker, defUnit, damage )
    if -1 == IsInTable(defUnit, A299_DefUnit) then
        local unitIndex = GetUnitUserData(realAtker)
        PauseUnit( defUnit, true )
        UnitAddAbility(defUnit,GetId("T212"))
        UnitAddAbility(defUnit,GetId('Arav'))
        UnitRemoveAbility(defUnit,GetId('Arav'))
        local index = AddArrAny(A299_DefUnit,defUnit)
        local timer = CreateTimer()
        TimerStart(timer, 0.02, true, time_rate)
        A299_TimerUp[index] = timer
        A299_Number[index] = 0
        A299_UnitIndex[index] = unitIndex
    end
end

function A299_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)

    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local tempSkill = 'T513'
   -- local modelScale = 1
    if 1 == skinType then
        tempSkill = 'T514'
    end
    
    local skillLv = thunderLv
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempSkill, skillLv, 3,"q082") 
  --  SetUnitScale(temp,modelScale,modelScale,modelScale )
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
end