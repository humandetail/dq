function A285_study(unit)
    SetHeroStr( unit, GetHeroStr(unit, false) + 20, false )
end

function A285_Action(unit)
    if(GetUnitAbilityLevel(unit, GetId('T501')) > 0 and GetUnitAbilityLevel(unit, GetId('T502')) > 0 and GetUnitAbilityLevel(unit, GetId('T503')) > 0)then
        return
    end
    if(GetUnitAbilityLevel(unit, GetId('T491')) > 0 and GetUnitAbilityLevel(unit, GetId('T492')) > 0 and GetUnitAbilityLevel(unit, GetId('T493')) > 0)then
        return
    end
    A285_A287_Ball(unit,1,0)
end