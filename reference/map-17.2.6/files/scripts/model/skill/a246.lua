function A246_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A246'))
    local tempName = "T414"
    if(GetUnitTypeId(unit) == GetId('G084')) then
        tempName = 'T418'
    elseif(GetUnitTypeId(unit) == GetId('G113')) then
        tempName = 'T397'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, level, 1,"q069")
    SetUnitUserData(temp, index)
    IssueTargetOrder(temp, "thunderbolt", defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    local Company = 0
    local temp
    for _ in _loop_() do
        local target = FirstOfGroup(unitG)
        if (nil == target) then break end
        GroupRemoveUnit(unitG, target)
        if(IsUnitOwnedByPlayer(target, Player(11)) and 0 < GetUnitState(target, UNIT_STATE_LIFE)) then 
            if(GetUnitTypeId(unit) == GetId('G113')) then
                CreateEffByUnit("Hero_DwarvenSniper_N3S_T_Target.mdx", target, "overhead", 1,1)
            else
                CreateEffByUnit("snipe target.mdx", target, "overhead", 1,1)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A246_damage(unit,defUnit)
    local level = GetUnitAbilityLevel(unit, GetId('A246'))
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local damage = 300 * level
    SetMagicDamagePoint( unit, 0, 500, loc_x, loc_y, damage )
end