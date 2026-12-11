function A052_Study(skillUnit, skillType )
    local player = GetOwningPlayer(skillUnit)
    AddPlayerTechResearched( player, GetId('k001'), 1 )
end