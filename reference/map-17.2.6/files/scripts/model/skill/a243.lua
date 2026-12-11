function A243_Action(unit)
    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A243'))
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    local Company = 0
    local tempName = "T412"
    if(GetUnitTypeId(unit) == GetId('G082')) then
        tempName = 'T419'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, level, 1 )
    SetUnitScale(temp,1,1,1 )
    SetUnitUserData(temp, index)  
    for _ in _loop_() do
        local defunit = FirstOfGroup(unitG)
        if (nil == defunit) then break end
        GroupRemoveUnit(unitG, defunit)
        if(IsUnitOwnedByPlayer(defunit, Player(11)) and 0 < GetUnitState(defunit, UNIT_STATE_LIFE)) then 
            IssueTargetOrder( temp, "thunderbolt", defunit )
            if(UnitIsHero(defunit)) then
                Company = Company + 5
            else
                Company = Company + 1
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    local damage = Company * level * GetHeroStr(unit, true)
    if Has_A_Item(unit) then
        damage = damage * 2
    end
    SetMagicDamagePoint( unit, 0, 600, loc_x, loc_y, damage )
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G081')) then
        CreateEffAtLoc("T1808.mdx", point, 1, 1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G082')) then
        CreateEffAtLoc("AZ_ESFrost_C1_Caster.mdx", point, 0.1, 1)
    else
        CreateEffAtLoc("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", point, 1, 1)
    end
    --刀圈秋季本 地动山摇
    if(100000 <= damage)then
        Mall_ActivityTask_Update_Autumn(GetOwningPlayer(unit),9,1)
    end
end