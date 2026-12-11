A380_Add_Damage = {}    
local A380_timer_buff = {}    
local A380_Unit = {}   
    
function A380_Action(unit, defUnit)
    --A380是自然之力，放技能会长树
    local level = GetUnitAbilityLevel(unit, GetId('A380'))
    if 0 == level then return end
    --概率
    local data = 0
    if 1 == level then
        data = 0
        if GetRandomPro(50) then
            data = 1
        end
    elseif 2 == level then
        data = 1
    elseif 3 == level then
        data = 1
        if GetRandomPro(50) then
            data = 2
        end
    elseif 4 == level then
        data = 2
    elseif 5 == level then
        data = 2
        if GetRandomPro(50) then
            data = 3
        end
    elseif 6 == level then
        data = 3
    end
    if 0 == data then return end
    local loc = GetUnitLoc(defUnit)
    local position
    for i = 1, data do
        position = PolarProjectionBJ(loc, GetRandomInt(200, 500), GetRandomInt(200, 500) )
        CreateEffAtLoc("Flamestrike Nature II.mdl", position, 2 , 1 )
        CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T354', 1, 10,"q143" ) 
    end

end

--结束删掉砍树buff
local function A380_Buff_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A380_timer_buff)
    local unit = A380_Unit[index]
    DestroyTimer(timer)
    if nil ~= unit and 0 ~= GetUnitTypeId(unit) then
        UnitRemoveAbility( unit, GetId('T355') )
    end
    A380_timer_buff[index] = nil
    A380_Unit[index] = nil
    A380_Add_Damage[index] = nil
end

--砍树
function A380_Kill_Tree(unit, mon)
    if GetUnitTypeId(mon) ==  GetId('q143') and 0 < GetUnitState(mon, UNIT_STATE_LIFE) then
        local index = GetUnitUserData(unit)
        if nil == A380_Add_Damage[index] then
            A380_Add_Damage[index] = 0
        end
        KillUnit(mon)
        A380_Add_Damage[index] = A380_Add_Damage[index] + 1
        if 6 < A380_Add_Damage[index] then
            A380_Add_Damage[index] = 6
        end
        if nil ~= A380_timer_buff[index] then
            DestroyTimer(A380_timer_buff[index])
            A380_timer_buff[index] = nil
            A380_Unit[index] = nil
        end
        UnitAddAbility(unit, GetId("T355"))
        local timer = CreateTimer()
        TimerStart(timer, 6, false, A380_Buff_end)
        A380_timer_buff[index] = timer
        A380_Unit[index] = unit
    end
end

--多召唤一个树人
function A380_tree_people(skillID, unit)
    local loc = GetUnitLoc(unit)
    local num = 1
    if(50 < GetRandomInt(1, 100)) then
        num = 2
    end
    local level = GetUnitAbilityLevel(unit, skillID)
    local unitIDArr = {"b100", "b101", "b102"}
    if(GetUnitTypeId(unit) == GetId('G055')) then
        unitIDArr = {"b147", "b148", "b149"}
    elseif(GetUnitTypeId(unit) == GetId('G092')) then
        unitIDArr = {"b192", "b193", "b194"}
    end
    if(0 == level) then
        return
    end
    local unitID = ""
    if(1 == level or 2 == level) then
        unitID = unitIDArr[1]
    elseif(3 == level or 4 == level) then
        unitID = unitIDArr[2]
    elseif(5 == level or 6 == level) then
        unitID = unitIDArr[3]
    end
    if("" == unitID) then
        return
    end
    local temp
    for i = 1, num do
        temp = CreateUnitAtLoc(GetOwningPlayer(unit), GetId(unitID), loc, 270)
        UnitApplyTimedLife(temp, GetId("BHwe"), 25)
        UnitBeComeEventHandler(unit, temp)
    end
end