function N576_Action(unit)
    local point =  GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T097',1, 1)
    IssueImmediateOrder( temp,"stomp") 
    CreateEffAtLoc("ChaoXinXingCJB.MDX", point,1,1)
    local HeroLife = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
    SetUnitState( unit, UNIT_STATE_LIFE,HeroLife)
end