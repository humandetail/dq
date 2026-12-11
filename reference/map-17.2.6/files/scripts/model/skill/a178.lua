local A178_timer = {}
local A178_defUnit ={}
local A178_Count = {}

local function A178_end(index)
    local unit = Tower_ALL[index]
    local timer = A178_timer[index]
    DestroyTimer(timer)
    A178_Count[index] = nil
    A178_timer[index] = nil
    A178_defUnit[index] = nil
end

local function A178_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A178_timer)
    local unit = Tower_ALL[index]
    local lvl = GetUnitAbilityLevel(unit, GetId('A178'))
    for i,v in pairs(A178_defUnit[index]) do
        if (nil ~= v and 0 < GetUnitState(v, UNIT_STATE_LIFE)) then
            SetMagicDamage( unit, v, lvl*100 )
        end
    end
    -- DisplayTextToForce(GetPlayersAll(), "进入伤害循环")
    A178_Count[index] = A178_Count[index] - 1
    if(A178_Count[index] <= 0) then
        A178_end(index)
    end
end

function A178_Action(unit)
    local point = GetUnitLoc(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A178_timer[index]
    if(timer ~= nil) then
        A178_end(index)
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local skillName = 'T185'
    local Num = 0
    local lvlnum = 0
    local Dur = 4
    local lvl = GetUnitAbilityLevel(unit, GetId('A178'))
    if(1 == lvl) then
        lvlnum = 4
    elseif (2 == lvl) then
        lvlnum = 4
    elseif (3 == lvl) then
        lvlnum = 5
    elseif (4 == lvl) then
        lvlnum = 5
    elseif (5 == lvl) then
        lvlnum = 6
    elseif (6 <= lvl) then
        lvlnum = 6
    end
    local defUnit
    A178_defUnit[index] = {}
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, skillName, GetUnitAbilityLevel(unit, GetId('A178')), 6)
    SetUnitUserData(temp, index)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if(nil == defUnit or lvlnum <= Num) then
            break
        end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            Num = Num + 1
            if( GetUnitTypeId(defUnit) ~= GetId('mBOS') and 
            GetUnitTypeId(defUnit) ~= GetId('m999') and 
            GetUnitTypeId(defUnit) ~= GetId('m998') and 
            GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and
            IsUnitOwnedByPlayer(defUnit, Player(11)) and
            false == IsShopBoss(defUnit)
            ) then
                Dur = 2          
            end
            if (true == TxShow and GetUnitTypeId(unit) == GetId('G065')) then
                CreateEffByUnit("AZ_heroEmber_C1.mdx", defUnit, "head", Dur,2)
                CreateEffByUnit("AZ_heroEmber_C2.mdx", defUnit, "origin", Dur,2)
            else
                CreateEffByUnit("Burning_Cage_1.mdx", defUnit, "origin", Dur)
            end
            IssueTargetOrder( temp, "ensnare", defUnit )
            SetMagicDamage( unit, defUnit, lvl*100 )
            AddArrAny(A178_defUnit[index], defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
    RemoveLocation(point)
    timer = CreateTimer()
    TimerStart(timer, 1, true, A178_loop)
    -- DisplayTextToForce(GetPlayersAll(), "主函数结束")
    A178_timer[index] = timer
    A178_Count[index] = Dur
end

