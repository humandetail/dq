local japi = require "jass.japi"
function A028_Action( skillTarLoc)
    local unit = GetTriggerUnit()
    local point = skillTarLoc
    local level = GetUnitAbilityLevel(unit, GetId('A028'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T009', level, 1.5)
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL))
    IssueImmediateOrder(temp, "stomp")

    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local range, damage
    if 1 == level then
        range = 300
        damage = 0.5
    elseif 2 == level then
        range = 350
        damage = 1.0
    elseif 3 == level then
        range = 400
        damage = 1.5
    elseif 4 == level then
        range = 450
        damage = 2.0
    elseif 5 == level then
        range = 500
        damage = 2.5
    elseif 6 == level then
        range = 600
        damage = 3.0
    end
    damage = damage * GetHeroInt(unit, false)
    SetMagicDamagePoint(unit, 0.5, range, loc_x, loc_y, damage)

    RemoveLocation(skillTarLoc)

    point = GetUnitLoc(temp)
    if(true == TxShow) then
        local eff = CreateEffAtLoc("Abilities\\Spells\\Orc\\EarthQuake\\EarthQuakeTarget.mdl", point, 1)
        japi.EXSetEffectSize( eff, 1 )
        japi.EXSetEffectSpeed( eff, 2 )
    end

    RemoveLocation(point)
end