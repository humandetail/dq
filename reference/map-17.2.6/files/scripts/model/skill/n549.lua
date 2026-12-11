local N549_Trees = {}
local N549_Timer = {}
local N549_Unit = {}

function N549_Damage(defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    local point = GetUnitLoc(defUnit)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 2000, null)

    local unit
    local arr = {}
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(false == IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and IsUnitType(unit, UNIT_TYPE_HERO) and -1 == IsInTable(unit, N549_Unit)) then
            arr[#arr + 1] = unit
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    if(0 < #arr) then
        IssueTargetOrder( defUnit, "cannibalize", arr[GetRandomInt( 1, #arr)] )
    end
end

local function time_end( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N549_Timer)
    DestroyTimer(timer)
    local trees = N549_Trees[index]
    for i,v in pairs(trees) do
        RemoveDestructable(v)
    end
    N549_Timer[index] = nil
    N549_Trees[index] = nil
    N549_Unit[index] = nil
end

function N549_Skill(unit, defUnit)
    local index = IsInTable(defUnit, N549_Unit)
    if(-1 ~= index) then
        return
    end
    index = AddArrAny(N549_Unit, defUnit)
    local treeArr = {}
    local countX
    local countY
    local distance = 300
    for i = 0, 10, 1 do
        countX = math.cos( i * 36 ) * distance
        countY = math.sin( i * 36 ) * distance
        treeArr[#treeArr + 1] = CreateDestructable( GetId('LTlt'), GetUnitX(defUnit) + countX, GetUnitY(defUnit) + countY, i * 36, 1.2, 0)
    end
    N549_Trees[index] = treeArr
    local timer = CreateTimer()
    TimerStart(timer, 10, false, time_end)
    N549_Timer[index] = timer
end