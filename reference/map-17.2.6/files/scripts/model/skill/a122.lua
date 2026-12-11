A122_Number = {}
local limitNumber = 3
function A122_Action( unit,defUnit)
    local Index = IsInTable(unit, Tower_ALL)
    A122_Number[Index] = 1
    local tempName = "T130"
    local skill = 'A122'
    if(GetUnitTypeId(unit) == GetId('G087')) then
        tempName = "T423"
        skill = 'A254'
    end
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, GetUnitAbilityLevel(unit, GetId(skill)), 1,"q029" )
    SetUnitUserData(temp, Index)  
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end

--war3吃屎的BUG延迟召唤幻象
local A122_Timer_Attack = {}
local A122_defUnit = {}
local function IssueTargetAttackTime()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A122_Timer_Attack)
    local unit = Tower_ALL[index]
    local defUnit = A122_defUnit[index]
    local skill = 'A122'
    if(GetUnitTypeId(unit) == GetId('G087')) then
        skill = 'A254'
    end
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T132',GetUnitAbilityLevel(unit, GetId(skill)), 1)
    SetUnitUserData(temp, index) 
    IssueTargetOrderById(temp, 852274, unit)

    DestroyTimer(timer)
    A122_Timer_Attack[index] = nil
    A122_defUnit[index] = nil
end

function A122_Eff(unit,defUnit)
    local number = 1
    if(Has_A_Item(unit))
    then
        number = limitNumber
    end
    local point = GetUnitLoc(defUnit)
    local Index = IsInTable(unit, Tower_ALL)
    --DisplayTextToForce(GetPlayersAll(), "3332")
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T131',1, 1)
    SetUnitUserData(temp, Index)  
    IssueTargetOrder( temp, "slow", defUnit )
    
    local timer_Attack = CreateTimer()
    TimerStart(timer_Attack, 0, false, IssueTargetAttackTime)
    A122_Timer_Attack[Index] = timer_Attack
    A122_defUnit[Index] = defUnit

    A122_Number[Index] = A122_Number[Index] + 1
    if (A122_Number[Index] > number) then
        A122_Number[Index] = nil
        --DisplayTextToForce(GetPlayersAll(), "1111退出")
        return
    end
    local tempName = "T130"
    local skill = 'A122'
    if(GetUnitTypeId(unit) == GetId('G087')) then
        tempName = "T423"
        skill = 'A254'
    end
    local unitFriend
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    for _ in _loop_() do
        unitFriend = FirstOfGroup(unitG)
        if (nil == unitFriend) then 
            A122_Number[Index] = nil
           -- DisplayTextToForce(GetPlayersAll(), "2222退出")
            break 
        end
        GroupRemoveUnit(unitG, unitFriend)
        if(IsUnitOwnedByPlayer(unitFriend, Player(11)) and unitFriend ~= defUnit and GetUnitState(unitFriend,UNIT_STATE_LIFE) > 0) then
            local temp3 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, GetUnitAbilityLevel(unit, GetId(skill)), 1,"q029" )
            SetUnitUserData(temp3, Index)  
            IssueTargetOrder( temp3, "thunderbolt", unitFriend )
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end
