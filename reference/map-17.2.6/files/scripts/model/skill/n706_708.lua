function N706_N708_Action(attacker, defUnit)
    local level = 1
    if(0 < GetUnitAbilityLevel(defUnit, GetId('N708'))) then
        level = 3
    elseif(0 < GetUnitAbilityLevel(defUnit, GetId('N707'))) then
        level = 2
    end
    local temp = CreateTempAndSetAbilityLv( GetOwningPlayer(defUnit), GetUnitLoc(attacker), 0, 'T140', level, 0.5 )
    IssueTargetOrder( temp, "slow", attacker )
end