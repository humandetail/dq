function A031_Action( )
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    local tempname = 'T034'
    if(GetUnitTypeId(skillUnit) == GetId('G097')) then
        CreateEffAtLoc("Hero_SlithereenGuard_N2S_R_target.mdx", point, 0.1,1)
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, tempname, GetUnitAbilityLevel(skillUnit, GetId('A031')), 1.0 )
    SetUnitUserData(temp, IsInTable(skillUnit, Tower_ALL))
    IssueImmediateOrder( temp, "stomp")

    local level = GetUnitAbilityLevel(skillUnit, GetId('A031'))
    local damage = 0
    if(1 == level) then
        damage = 260
    elseif (2 == level) then
        damage = 480
    elseif (3 == level) then
        damage = 700
    elseif (4 == level) then
        damage = 920
    elseif (5 == level) then
        damage = 1040
    elseif (6 == level) then
        damage = 1260
    else    
        damage = 0
    end
    if(0 == damage) then
        return
    end
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)

    local unit
    local effLoc
    local effName
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            effLoc = GetUnitLoc(unit)
            SetPhyDamage( skillUnit, unit, damage )
            if(GetUnitTypeId(skillUnit) == GetId('G044')) then
                effName = "DaYuRen_1.mdx"
            elseif(GetUnitTypeId(skillUnit) == GetId('G097')) then
                effName = "Hero_SlithereenGuard_N2S_B_stun.mdx"
            else
                effName = "Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl"
            end
            CreateEffAtLoc(effName, effLoc, 0.5)
            RemoveLocation(effLoc)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end