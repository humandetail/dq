
function A312_study(unit)
    local HeroAgi = GetHeroAgi(unit, false)
    SetHeroAgi( unit, HeroAgi + 100, true )
    A312_SetAClolor(unit)
end

function A312_SetAClolor(unit)
    local number = 100 - GetUnitAbilityLevel(unit, GetId('A312')) * 15
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(number))
end
