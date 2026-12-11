function A286_study(unit)
    SetHeroAgi( unit, GetHeroAgi(unit, false) + 20, false )
end

function A286_Action(unit)
    if(GetUnitAbilityLevel(unit, GetId('T504')) > 0 and GetUnitAbilityLevel(unit, GetId('T505')) > 0 and GetUnitAbilityLevel(unit, GetId('T506')) > 0)then
        return
    end
    if(GetUnitAbilityLevel(unit, GetId('T494')) > 0 and GetUnitAbilityLevel(unit, GetId('T495')) > 0 and GetUnitAbilityLevel(unit, GetId('T496')) > 0)then
        return
    end
    A285_A287_Ball(unit,10,1)
end 