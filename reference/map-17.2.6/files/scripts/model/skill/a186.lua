local A186_Timer = {}
local A186_DefUint = {}
local A186_Local_Data = {}

local onceDistance = 40

function A186_Action(unit,skillTarLoc) 
    local index = GetUnitUserData(unit)
    local point =  GetUnitLoc(unit)
    local tempName = "T205"
    if(GetUnitTypeId(unit) == GetId('G085')) then
        tempName = "T420"
    end
    local level = GetUnitAbilityLevel(unit, GetId('A186'))
    local tempId = "q041"
    if(Has_A_Item(unit)) then
        --tempId = "q041"
        level = level + 6
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, level, 1,tempId)
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "shockwave", skillTarLoc )
end

local function A186_End(index)
    local timer = A186_Timer[index]
    DestroyTimer(timer)
    A186_Timer[index] = nil
    A186_DefUint[index] = nil
    A186_Local_Data[index] = nil
end

local function A186_Time_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A186_Timer)
    local dataArr = A186_Local_Data[index]
    local defUnit = A186_DefUint[index]
    if(0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        local angle = dataArr[1]
        local distance = onceDistance
        local loc_x = GetUnitX(defUnit) + distance * Cos(math.rad(angle))
        local loc_y = GetUnitY(defUnit) + distance * Sin(math.rad(angle))
        local pointDef = Location(loc_x,loc_y)
        SetUnitPositionLoc(defUnit,pointDef)
        dataArr[2] = dataArr[2] - 1
        A186_Local_Data[index] = dataArr
        --DisplayTextToAll(index.."加"..dataArr[2], 1)
        if(dataArr[2] <= 0) then
            A186_End(index)
        end
    else
        A186_End(index)
    end
end

function A186_Damage(unit, defUnit)
    if(0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        local point = GetUnitLoc(unit)
        local pointDef = GetUnitLoc(defUnit)
        local angle = AngleBetweenPoints(point,pointDef)
        local distance = DistanceBetweenPoints(point,pointDef) + onceDistance
        local loc_x = GetUnitX(unit) + distance * Cos(math.rad(angle))
        local loc_y = GetUnitY(unit) + distance * Sin(math.rad(angle))
        pointDef = Location(loc_x,loc_y)
        SetUnitPositionLoc(defUnit,pointDef)

        local index = IsInTable(defUnit, A186_DefUint)
        if(-1 == index) then
            index = AddArrAny(A186_DefUint, defUnit)
        end
        local timer = A186_Timer[index]
        if(nil ~= timer) then
         -- return 
            A186_End(index)
        end
        timer = CreateTimer()
        TimerStart(timer, 0.05, true, A186_Time_Loop)
        local dataArr = {}
        --此时坐标
        dataArr[1] = angle
        --循环次数
        dataArr[2] = 3
        A186_Local_Data[index] = dataArr
        A186_Timer[index] = timer
        A186_DefUint[index] = defUnit
        --DisplayTextToAll("攻击间隔", 1)	
    end
end

function A186_End_A188(defUnit)
    local index = IsInTable(defUnit, A186_DefUint)
    if(-1 ~= index) then
        A186_End(index)
    end
end