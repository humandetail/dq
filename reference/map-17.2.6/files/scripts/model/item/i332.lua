
function i332_Action(unit)
    local index = GetUnitUserData(unit)
    local HeroStr = GetHeroStr(unit, true)
    local HeroAgi = GetHeroAgi(unit, true)
    local HeroInt = GetHeroInt(unit, true)
    if(HeroStr > HeroAgi and HeroStr > HeroInt)then
        UnitAddAbility(unit,GetId("I288"))
        UnitMakeAbilityPermanent( unit, true, GetId("I288") )
    elseif(HeroAgi > HeroStr and HeroAgi > HeroInt)then
        UnitAddAbility(unit,GetId("I289"))
        UnitMakeAbilityPermanent( unit, true, GetId("I289") )
    else
        UnitAddAbility(unit,GetId("I290"))
        UnitMakeAbilityPermanent( unit, true, GetId("I290") )
    end
end

function i332_Close(unit)
    UnitRemoveAbility( unit, GetId('I288'))
    UnitRemoveAbility( unit, GetId('I289'))
    UnitRemoveAbility( unit, GetId('I290'))
end