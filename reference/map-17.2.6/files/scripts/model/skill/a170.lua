local japi = require "jass.japi"
local A170_timer = {}
local A170_unit = {}
local A170_TarPos = {}
local function A170_eff_show()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A170_timer)
    DestroyTimer(timer)
    A170_timer[index] = nil
    local unit = A170_unit[index]
    local skillTarLoc = A170_TarPos[index]
    if(nil == unit or nil == skillTarLoc) then
        return
    end
    local tempname = "T181"
    if(GetUnitTypeId(unit) == GetId('G095')) then
        tempname = "T467"
    end
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempname, 1, 1.5, 'q038' )
    IssuePointOrderLoc( temp, "breathoffire", skillTarLoc)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    RemoveLocation(point) 
    RemoveLocation(skillTarLoc)
end

function A170_Action( skillTarLoc )
    local unit = GetTriggerUnit()
    local point = GetUnitLoc(unit)
    local tempname = "T180"
    if(GetUnitTypeId(unit) == GetId('G095')) then
        tempname = "T466"
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempname, GetUnitAbilityLevel(unit, GetId('A170')), 1.5 )
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    IssuePointOrderLoc( temp, "breathoffire", skillTarLoc)
    local index = GetUnitUserData(unit)
    local timer = A170_timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.3, false, A170_eff_show)
    A170_timer[index] = timer
    A170_unit[index] = unit
    A170_TarPos[index] = skillTarLoc
    --RemoveLocation(skillTarLoc)  
end

function A170_Damage(realAtker, defUnit)
    japi.EXSetEventDamage(0)
    if(nil == realAtker) then
        return
    end
    local level = GetUnitAbilityLevel(realAtker, GetId('A170'))
    if(1 > level or 6 < level) then
        level = 1
    end
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(realAtker), point, 0, 'T184', level, 1 )
    IssueTargetOrder( temp, "slow", defUnit )
end