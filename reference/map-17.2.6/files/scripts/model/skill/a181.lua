local A181_Count = {}
local A181_timer = {}
local A181_defunit = {}

local function A181_Arr(Arr,index)
    if(nil == Arr[index]) then
        Arr = {}
        Arr[index] = Arr
    end
    return Arr[index]
end

local function A181_End()
    local timer = GetExpiredTimer()
    local index = 0
    local count = 0
    for i,v in pairs(A181_timer) do
        count = IsInTable(timer, A181_timer[i])
        if(-1 ~= count) then
            index = i
            break
        end
    end
    local defUnit = A181_defunit[index][count]
    DestroyTimer(timer)
    UnitRemoveAbility(defUnit, GetId("T203"))
    UnitRemoveAbility(defUnit, GetId('T204'))
    UnitRemoveAbility(defUnit, GetId('T470'))
    A181_Count[index][count] = nil
    A181_timer[index][count] = nil
    A181_defunit[index][count] = nil
end

function A181_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A181'))
    local A181_Max = 0
    local A181_Num = 0
    if(1 == skillLv) then
        A181_Max = 3
        A181_Num= 0
    elseif(2 == skillLv) then
        A181_Max = 3
        A181_Num = 3
    elseif(3 == skillLv) then
        A181_Max = 4
        A181_Num = 7
    elseif(4 == skillLv) then
        A181_Max = 4
        A181_Num = 11
    elseif(5 == skillLv) then
        A181_Max = 5
        A181_Num =16
    elseif(6 <= skillLv) then
        A181_Max = 5
        A181_Num = 21
    end
    local unitG = CreateGroup()
    local mon
    local count

    local Skill_Count
    local temp
    local timer

    local tempname = "T204"
    if(GetUnitTypeId(unit) == GetId('G100')) then
        tempname = "T470"
    end
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 550, null)
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then    
            A181_timer[index] = A181_Arr(A181_timer,index)
            A181_Count[index] = A181_Arr(A181_Count,index)
            A181_defunit[index] = A181_Arr(A181_defunit,index)
            --根据技鼻涕的层数选择减甲的技能等级
            if(-1 ~= IsInTable(mon,A181_defunit[index]))then
                count = IsInTable(mon,A181_defunit[index])
                A181_Count[index][count] = A181_Count[index][count]  + 1
                if( A181_Max <= A181_Count[index][count]) then
                    A181_Count[index][count] = A181_Max
                end
            else
                count = AddArrAny(A181_defunit[index],mon)
                A181_Count[index][count] = 1
            end
            --多个刚背不能叠加
            Skill_Count = A181_Num + A181_Count[index][count]
            if (Skill_Count < GetUnitAbilityLevel(mon, GetId('T203'))) then
                Skill_Count = GetUnitAbilityLevel(mon, GetId('T203'))
            end 
            --设置技能减甲
            UnitRemoveAbility(mon, GetId('T203'))
            UnitAddAbility(mon,GetId('T203'))
            SetUnitAbilityLevel(mon, GetId('T203'),Skill_Count)
            --设置减速技能
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempname,A181_Count[index][count], 1)
            SetUnitUserData(temp, index)  
            IssueTargetOrder( temp, "parasite", mon )
            -- DisplayTextToForce(GetPlayersAll(), " 移动速度: " ..  GetUnitMoveSpeed(mon))
            if(nil ~= A181_timer[index][count]) then
                DestroyTimer(A181_timer[index][count])
                timer = CreateTimer()
                TimerStart(timer, 12, false, A181_End)
                A181_timer[index][count] = timer
            else    
                timer = CreateTimer()
                TimerStart(timer, 12, false, A181_End)
                A181_timer[index][count] = timer
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end