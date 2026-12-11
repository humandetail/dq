
function N511_Action( )
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T032', 1, 1 )
    IssueImmediateOrder( temp, "innerfireoff" )
    IssueTargetOrder( temp, "innerfire", skillUnit )
end