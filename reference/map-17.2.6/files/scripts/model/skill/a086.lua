function A086_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local HeroStr = GetHeroStr(unit, true)
    local level = HeroStr/100
    -- DisplayTextToForce(GetPlayersAll(), level)
    local skillID = GetSpellAbilityId()
    local point = GetUnitLoc(unit)
    if (level <= 1) then
        level = 1
    end
    if (level > 11) then
        level = 11
    end
    level = math.floor(level)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T089', level, 1 )
   -- DisplayTextToForce(GetPlayersAll(), level)
    IssueImmediateOrder( temp, "stomp" )
    --DisplayTextToForce(GetPlayersAll(), "马甲结束")
end
  