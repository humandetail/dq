function A192_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A192'))
    local Damage
    -- local atk = GetUnitState(skillUnit, ConvertUnitState(0x12)) + GetUnitState(skillUnit, ConvertUnitState(0x13))
    if(skillLv == 6) then
        Damage = 5000
    elseif(skillLv == 5) then
        Damage = 4200
    elseif(skillLv == 4) then
        Damage = 3400
    elseif(skillLv == 3) then
        Damage = 2600
    elseif(skillLv == 2) then
        Damage = 1800
    else
        Damage = 1000
    end
    Damage = Damage + GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.13

    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T213', 1, 2)
    SetUnitUserData(temp, index)
    if(IsYeMoNightBuff(unit))then
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
        local boundary = 350
        SetPhyDamagePoint( unit,delaytime,boundary,loc_x,loc_y,Damage )
        if(GetUnitTypeId(unit) == GetId('G071')) then
            CreateEffAtLoc("T659.mdx", point, 1.5,1.5)
        else
            CreateEffAtLoc("devilslam.mdx", point, 1.5,1)
        end
        local unitG = CreateGroup()
        local tarUnit
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, boundary, null)
        for _ in _loop_() do
            tarUnit = FirstOfGroup(unitG)
            if (nil == tarUnit) then break end
            GroupRemoveUnit(unitG, tarUnit)
            if(IsUnitOwnedByPlayer(tarUnit, Player(11)) and 0 < GetUnitState(tarUnit, UNIT_STATE_LIFE)) then
                IssueTargetOrder( temp, "slow", tarUnit )
            end
        end
        --清空和删掉单元组
        GroupClear(unitG)
        DestroyGroup(unitG) 
    else
        SetPhyDamage(unit, defUnit, Damage)
        if(GetUnitTypeId(unit) == GetId('G071')) then
            --CreateEffAtLoc("warpdarkcaster.mdx", point, 1,0.5)
            CreateEffByUnit("warpdarkcaster.mdx", defUnit, "orign", 1)
        else
            CreateEffByUnit("Abilities\\Spells\\Undead\\DeathPact\\DeathPactTarget.mdl", defUnit, "overhead", 1)
        end
        IssueTargetOrder( temp, "slow", defUnit )
    end
end