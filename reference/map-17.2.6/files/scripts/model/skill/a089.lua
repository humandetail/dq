A089_Number = {}
local number = 6
function A089_Action( unit,defUnit)
    local Index = IsInTable(unit, Tower_ALL)
    A089_Number[Index] = 1
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T090', GetUnitAbilityLevel(unit, GetId('A089')), 1,"q024" )
    SetUnitUserData(temp, Index)  
    IssueTargetOrder( temp, "thunderbolt", defUnit )
   -- A089_loop(unit,defUnit)
end

function A089_Eff (unit,defUnit)
    local point = GetUnitLoc(defUnit)
    local Index = IsInTable(unit, Tower_ALL)
    --DisplayTextToForce(GetPlayersAll(), "3332")
    if(true == TxShow) then
        CreateEffAtLoc("SJ_XF.MDX", point, 4,1)
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T091',GetUnitAbilityLevel(unit, GetId('A090')), 1, "q001")
    SetUnitUserData(temp, Index)  
    IssueImmediateOrder( temp,"stomp")
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T092', 1,4)

    A089_Number[Index] = A089_Number[Index] + 1
    if (A089_Number[Index] > number) then
        A089_Number[Index] = nil
        return
    end
    local unitFriend 
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        unitFriend = FirstOfGroup(unitG)
        if (nil == unitFriend) then 
            A089_Number[Index] = nil
           -- DisplayTextToForce(GetPlayersAll(), "2222退出")
            break 
        end
        GroupRemoveUnit(unitG, unitFriend)
        --  GetUnitAbilityLevel(unitFriend, GetId('B090')) > 0 and
        if(IsUnitOwnedByPlayer(unitFriend, Player(11)) and unitFriend ~= defUnit and -1 ~=IsInTable(unitFriend, A091_DefUnits) and GetUnitState(unitFriend,UNIT_STATE_LIFE) > 0) then
            local temp3 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T090', GetUnitAbilityLevel(unit, GetId('A089')), 1,"q024" )
            SetUnitUserData(temp3, Index)  
            IssueTargetOrder( temp3, "thunderbolt", unitFriend )
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end
