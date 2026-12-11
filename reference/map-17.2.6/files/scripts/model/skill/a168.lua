function A168_Action()
    local tempUnit = GetSummonedUnit()
    local unit = GetSummoningUnit()
    local skillLv_A168 = GetUnitAbilityLevel(unit, GetId('A168'))
    local skillId = ""
    if(skillLv_A168 == 1) then
        skillId = "N719"
    elseif(skillLv_A168 == 2) then
            skillId = "N720"
        elseif(skillLv_A168 == 3) then
            skillId = "N721"
        elseif(skillLv_A168 == 4) then
            skillId = "N722"
        elseif(skillLv_A168 == 5) then
            skillId = "N723"
        elseif(skillLv_A168 == 6) then
            skillId = "N724"
    end
    if(skillId ~= "") then
        UnitAddAbility(tempUnit,GetId(skillId))
    end
end