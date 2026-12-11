local japi = require 'jass.japi'
function A216_study(skillUnit,skillType)
    local skillLv = GetUnitAbilityLevel(skillUnit, GetId('A216'))
    UnitRemoveAbility( skillUnit, GetId("T275"))
    UnitAddAbility( skillUnit, GetId('T275') )    
    UnitMakeAbilityPermanent( skillUnit, true, GetId("T275") )
    SetUnitAbilityLevel(skillUnit, GetId("T275"),skillLv)
end

function A216_Action()
    local unit = GetSummoningUnit()
    local tempUnit = GetSummonedUnit()
    local skillLv = GetUnitAbilityLevel(unit, GetId('A216'))
    UnitAddAbility( tempUnit, GetId('T275'))
    SetUnitAbilityLevel(tempUnit, GetId("T275"),skillLv)
end

function A216_lightattack(attacker, defUnit)   
    japi.EXSetEventDamage(0)
    IssueTargetOrder( attacker, "chainlightning", defUnit)      
end
