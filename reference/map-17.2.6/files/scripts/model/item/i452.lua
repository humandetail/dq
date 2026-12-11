function i452_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit) 
    local point =  GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T716', 1, 2, "q146")
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
end

function i452_Damage(realAtker, defUnit)
    local heroStr = GetHeroStr(realAtker, true)
    local damage = heroStr * 20
    SetPhyDamage(realAtker, defUnit, damage)
    --print_test(damage, 5)
end
