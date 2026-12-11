
local i322_Unit = {}
local i322_Count = {}
local japi = require "jass.japi"
function i322_Action()
    local attacker = GetEventDamageSource()
    if(nil == attacker or GetHeroAgi(attacker, true) < GetHeroInt(attacker, true) or  GetHeroAgi(attacker, true) < GetHeroStr(attacker, true)) then
        return
    end
    local defUnit = GetTriggerUnit()
    local index = IsInTable(attacker, i322_Unit)
    if(-1 == index) then
        index = AddArrAny(i322_Unit, attacker)
        i322_Count[index] = 0
    end
    i322_Count[index] = i322_Count[index] + 1
    if(10 <= i322_Count[index]) then
        local tempname = 'T426'
        if(true == TxShow) then
            tempname = 'T077'
        end
        i322_Count[index] = 0
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), GetUnitLoc(attacker), 0, tempname, 1, 2, 'q018' )
        SetUnitUserData(temp, IsInTable(attacker, Tower_ALL))
        IssuePointOrderLoc( temp, "carrionswarm", GetUnitLoc(defUnit))
    end
end


function i322_Damage(attacker, defUnit)
    japi.EXSetEventDamage(0)
    local unit = Tower_ALL[GetUnitUserData(attacker)]
    if(nil == unit or 0 >= GetUnitState( unit, UNIT_STATE_LIFE)) then
        return
    end
    local atkCool = GetUnitState(unit, ConvertUnitState(0x25))
    local atkSpeed = GetUnitState(unit, ConvertUnitState(0x51))
    local heroAgi = GetHeroAgi(unit, true)
    local damage = math.floor( 7 / atkCool * 900  + atkSpeed * 1300 ) + heroAgi * 3.5
    if(1000 > damage) then
        damage = 1000
    end

    local temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId("q019"), GetUnitLoc(unit), 0)
    UnitApplyTimedLife(temp, GetId("BHwe"), 1)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    SetRealDamage(temp, defUnit, damage)
    --DisplayTextToAll("攻击间隔".. atkCool, 1)	
    --DisplayTextToAll("攻击速度".. atkSpeed, 1)
    --DisplayTextToAll("伤害".. damage, 1)	
    
    --SetRealDamage(unit, defUnit, damage)
    --CreateTextTagByUnit(damage, 0.03, defUnit)
end