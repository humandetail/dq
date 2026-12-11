
function N559_Action( unit, tarLoc )
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T074', 1, 1 ) 
    IssuePointOrderLoc( temp, "clusterrockets", tarLoc )
end