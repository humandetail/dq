local japi = require "jass.japi"
--衰老增加buff
function A102_Action(unit,skillTarLoc)
    local level = GetUnitAbilityLevel(unit, GetId('A102'))
    local index = IsInTable(unit, Tower_ALL)
    local defUnit
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    --创建一个单元组
    local unitG = CreateGroup()
    --把目标区域的单位放入这个单元组
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)
    --遍历这个单元组 
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, 'T098', 1, 2)
    SetUnitUserData(temp, index)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "slow", defUnit )
            -- DisplayTextToForce(GetPlayersAll(), "j")
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  

    RemoveLocation(skillTarLoc)
end