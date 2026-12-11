local A067_Timer = {}
local japi = require 'jass.japi'

local function A067_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A067_Timer)
    DestroyTimer(timer)
    A067_Timer[index] = nil
end


function A067_Action(unit, defUnit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A067_Timer[index]
    if(nil ~= timer) then
        return
    end
    local randomInt = GetRandomInt(1, 100)
    local num = 15 + GetHeroStr(unit, true) / 100 * 5
    if(60 < num) then
        num = 60
    end
    if(num < randomInt) then
        return
    end
    local point = GetUnitLoc(defUnit)
    local skillLv
    local skillName
    if(GetUnitTypeId(unit) == GetId('G059')) then
        skillLv = GetUnitAbilityLevel(unit, GetId('A148'))
        skillName = 'T162'
    else
        skillLv = GetUnitAbilityLevel(unit, GetId('A067'))
        skillName = 'T059'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), skillLv, skillName, 1, 3, "q149")
    IssuePointOrderLoc(temp, "clusterrockets", point)
    SetUnitUserData(temp, index)
    RemoveLocation(point)

    timer = CreateTimer()
    TimerStart(timer, 2.4, false, A067_Time_Over)
    A067_Timer[index] = timer
end

function A067_Damage(unit,defUnit) 
    japi.EXSetEventDamage(0)
    local skillLv
    if(GetUnitTypeId(unit) == GetId('G059')) then
        skillLv = GetUnitAbilityLevel(unit, GetId('A152'))
    else
        skillLv = GetUnitAbilityLevel(unit, GetId('A067'))
    end
    local damage = 0
    if 1 == skillLv then
        damage = 150
    elseif 2 == skillLv then
        damage = 275
    elseif 3 == skillLv then
        damage = 420
    elseif 4 == skillLv then
        damage = 650
    elseif 5 == skillLv then
        damage = 860
    elseif 6 == skillLv then
        damage = 1120
    end
    damage = damage + GetHeroStr(unit, false)
    SetRealDamage(unit, defUnit, damage)
end
