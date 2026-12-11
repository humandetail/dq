local japi = require "jass.japi"
function A001_Action( )
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    if(-1 == index)
    then
        index = #Tower_ALL + 1
        Tower_ALL[index] = unit
    end
    local Tname = 'T001'
    if(GetUnitTypeId(unit) == GetId('G053')) then
        Tname = 'T135'
    end
    local angle = 0
    local temp = nil
    local point = nil
    for i = 1, 20, 1 do
        point = GetUnitLoc(unit)
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, i * 18, Tname, 1, 3, "q014" )
        RemoveLocation(point)
        SetUnitUserData(temp, index)
        point = GetUnitLoc(temp)
        IssuePointOrderLoc( temp, "carrionswarm", point)
        RemoveLocation(point)
    end
end

function A001_Damage(realAtker, defUnit)
    japi.EXSetEventDamage(0)
    local index = IsInTable(realAtker, Tower_ALL)
    local soulNum = A002_table[index]
    if(nil == soulNum or 0 == soulNum) then
        return
    end
    local damage = soulNum * 20 + GetUnitState(realAtker, ConvertUnitState(0x12)) + GetUnitState(realAtker, ConvertUnitState(0x13))
    SetMagicDamage( realAtker, defUnit, damage )
end