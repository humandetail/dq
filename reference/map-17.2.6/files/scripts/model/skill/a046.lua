local japi = require "jass.japi"
function A046_Action( )
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    local index = IsInTable(skillUnit, Tower_ALL)
    
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1050, null)

    local skillName = 'T031'
    if(GetUnitTypeId(skillUnit) == GetId('G050')) then
        skillName = 'T133'
    end
    local unit
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, skillName, GetUnitAbilityLevel(skillUnit, GetId('A046')), 5, "q003" )
    SetUnitUserData(temp, index)
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "deathcoil", unit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
    RemoveLocation(point)
end

function A046_Damage()
    local temp = GetEventDamageSource()
    local attacker = Tower_ALL[GetUnitUserData(temp)]
    local defUnit = GetTriggerUnit()
    if(nil == attacker) then
        return
    end
    local level = GetUnitAbilityLevel(attacker, GetId('A046'))
    local damage = 0
    local HeroInt = GetHeroInt(attacker, true)
    if(1 == level) then
        damage = 600 + 2 * HeroInt
    elseif (2 == level) then
        damage = 800 + 2.5 * HeroInt
    elseif (3 == level) then
        damage = 1000 + 3 * HeroInt
    elseif (4 == level) then
        damage = 1200 + 3.5 * HeroInt
    elseif (5 == level) then
        damage = 1400 + 4 * HeroInt
    elseif (6 == level) then
        damage = 1600 + 4.5 * HeroInt
    end
    if(0 == damage) then
        return
    end
    if(50 > GetRandomInt(1, 100) and Has_A_Item(attacker)) then
        damage = damage*2
        local point = GetUnitLoc(defUnit)
        local tempAAA = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T066', 1, 1 )
        SetUnitUserData(tempAAA, IsInTable(attacker, Tower_ALL)) 
        IssueTargetOrder( tempAAA, "thunderbolt", defUnit )
        --CreateEffByUnit("Abilities\\Spells\\Items\\AIil\\AIilTarget.mdl", defUnit, "origin", 1.0)
    end
    SetMagicDamage( attacker, defUnit, damage )
end
