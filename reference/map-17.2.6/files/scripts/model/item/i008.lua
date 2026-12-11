local function i008_End(attacker)
    if nil ~= attacker and 0 < GetUnitAbilityLevel(attacker, GetId('I344')) then
        UnitRemoveAbility( attacker, GetId("I344"))
    end
end

function i008_Atk(attacker, defUnit)
    if 0 < GetUnitAbilityLevel(attacker, GetId('I344')) then
        return
    end
    UnitAddAbility( attacker, GetId("I344") )
    delayTimeRunFunc(i008_End, 3, {attacker})
    CreateEffByUnit("Abilities\\Spells\\Orc\\Bloodlust\\BloodlustTarget.mdl", attacker, "hand", 3)
end