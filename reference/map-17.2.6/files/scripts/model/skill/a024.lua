local japi = require "jass.japi"
function A024_Action( )
    local damage = japi.GetEventDamage(0)
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local level = GetUnitAbilityLevel(attacker, GetId('A024'))
    local A024_AGI = GetHeroAgi(attacker, true)
    local addDamage = 0
    if(1 == level) then
        addDamage = A024_AGI * 0.5 + 200
    elseif (2 == level) then
        addDamage = A024_AGI * 0.6 + 400
    elseif (3 == level) then
        addDamage = A024_AGI * 0.7 + 600
    elseif (4 == level) then
        addDamage = A024_AGI * 0.8 + 800
    elseif (5 == level) then
        addDamage = A024_AGI * 0.9 + 1000
    elseif (6 == level) then
        addDamage = A024_AGI * 1 + 1200
    else    
        addDamage = 0
    end
    if(0 == addDamage) then
        return
    end
    --japi.EXSetEventDamage(damage + addDamage)
    SetPhyDamage( attacker, defUnit, addDamage )

    --创建特效在单位上
    if(true == TxShow) then
        local effName = "Abilities\\Spells\\Orc\\Disenchant\\DisenchantSpecialArt.mdl"
        if(GetUnitTypeId(attacker) == GetId('G106')) then
            effName = "PaiPaiSkinEff2.MDX"
        end
        CreateEffByUnit(effName, defUnit, "overhead", 1)
    end
end

function A024_AAA(unit)
    local point = GetUnitLoc(unit)
    local index = IsInTable(unit, Tower_ALL)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'N015', 1, 2 )
    SetUnitUserData(temp, index) 
    IssueImmediateOrder( temp, "creepthunderclap" )
    --CreateEffAtLoc("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", GetUnitLoc(attacker), 0.5,4)
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", unit, "origin", 1)
    end
end
