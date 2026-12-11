function A287_study(unit)
    SetHeroInt( unit, GetHeroInt(unit, false) + 20, false )
end

function A287_Action(unit)
    if(GetUnitAbilityLevel(unit, GetId('T507')) > 0 and GetUnitAbilityLevel(unit, GetId('T508')) > 0 and GetUnitAbilityLevel(unit, GetId('T509')) > 0)then
        return
    end
    if(GetUnitAbilityLevel(unit, GetId('T497')) > 0 and GetUnitAbilityLevel(unit, GetId('T498')) > 0 and GetUnitAbilityLevel(unit, GetId('T499')) > 0)then
        return
    end
    A285_A287_Ball(unit,100,2)
end 