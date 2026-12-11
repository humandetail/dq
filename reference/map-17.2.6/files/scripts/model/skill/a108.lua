function A108_Action(unit,skillTarLoc)
    local Player = GetOwningPlayer(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A108'))
    local addMax = 10
    if(1 == skillLv) then
        addMax = 10
    elseif(2 == skillLv) then 
        addMax = 9
    elseif(3 == skillLv) then
        addMax = 8
    elseif(4 == skillLv) then
        addMax = 7
    elseif(5 == skillLv) then
        addMax = 6
    elseif(6 == skillLv) then
        addMax = 4
    end
    local PlayerId = GetConvertedPlayerId(GetOwningPlayer(unit))
    local damage = GetPlayerState(Player, PLAYER_STATE_RESOURCE_GOLD)/(addMax * SR_LianJin_Flag[PlayerId]) + 150 * skillLv
    if(damage > 60000)then
        damage = 60000
    end
    for i = 1, 6, 1 do
        SetPhyDamagePoint( unit,(i - 1),500,loc_x,loc_y,damage )
    end
    --DisplayTextToForce(GetPlayersAll(), damage)
    if(true == TxShow) then
        CreateEffAtLoc("SuanWu.mdx",skillTarLoc, 5,1.5)
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T102', skillLv, 5)

end
