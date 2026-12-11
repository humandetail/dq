function N573_Action()
    local defUnit = GetTriggerUnit()
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)

    --local number = 0
    local unit
    local temp
    local point = GetUnitLoc(defUnit)
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and false == IsWorker(unit) and false == IsBOX(unit) and 0 >= GetUnitAbilityLevel(unit, GetId('B094'))) then
--[[             if(0 == number) then
                IssueImmediateOrder( defUnit, "berserk" )
                number = 1
                --CreateEffAtLoc("SiWangXuanFeng.MDX", point,0.8,5)
                CreateEffByUnit("SiWangXuanFeng.MDX", defUnit, "origin", 1)
            end ]]
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(defUnit), point, 0, 'T096', 1, 1 )
            IssueTargetOrder( temp, "innerfire", unit )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    CreateEffAtLoc("SiWangXuanFeng.MDX", point,1,1)
   -- CreateEffByUnit("SiWangXuanFeng.MDX", temp, "origin", 1)
end