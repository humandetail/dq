function P100_Action(defUnit)

    --援助面板累计
    if(0 < GetUnitAbilityLevel(defUnit, GetId('B111')) or 0 < GetUnitAbilityLevel(defUnit, GetId('B112')))then
        local unit = GetTriggerUnit()
        local playerID = GetPlayerId(GetOwningPlayer(unit))
        local index = playerID + 1
        Abyss_Help_Count[index] = Abyss_Help_Count[index] + 1
    end
    UnitRemoveBuffs( defUnit, false, true )
    PauseUnit( defUnit, false )
    SetUnitFlyHeight( defUnit, GetUnitDefaultFlyHeight(defUnit), 0.00 )
    CreateEffByUnit("Abilities\\Spells\\Items\\AIvi\\AIviTarget.mdl", defUnit, "origin", 1, 1)
end