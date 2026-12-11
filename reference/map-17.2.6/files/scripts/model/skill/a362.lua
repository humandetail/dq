


function A362_Action(unit, skillID, defUnit)
    local index = GetUnitUserData(unit)

    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, skillID)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T715', level, 1 )
    SetUnitUserData(temp, index)  
    IssueTargetOrder( temp, "slow", defUnit )

--[[     local damage = math.ceil(GetHeroStr(unit, true) * level  + level * 300)
    SetRealDamage( unit, defUnit, damage ) ]]
end

