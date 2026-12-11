local japi = require "jass.japi"
local A316_nowNumber = {}
local A316_Timers = {}
local A316_point = {}
local nowNumber = {}

local function A316_Skill_Point(point, unit, tarUnitArr)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    local scale = 480
    if(Has_A_Item(unit)) then
        scale = 600
    end
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, scale, null)
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            --设置单位动画播放速度
            SetUnitTimeScale(defUnit, 0)
            --暂停单位
            PauseUnit( defUnit, true )
            --给个技能
            UnitAddAbility( defUnit, GetId("J104") )
            UnitMakeAbilityPermanent( defUnit, true, GetId("J104") )
            if(IsInTable(defUnit, tarUnitArr) == -1)then
                --存入一个组里
                AddArrAny(tarUnitArr, defUnit)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
end

local function A316_Skill_Clear(index)
    local timer = A316_Timers[index]
    if(nil ~= timer) then
       DestroyTimer(timer)
    end
    for i,v in pairs(nowNumber[index]) do
        --设置单位动画播放速度
        SetUnitTimeScale(v, 1)
        --继续单位
        PauseUnit( v, false )
        --删除技能
        UnitRemoveAbility( v, GetId('J104'))
    end
    A316_Timers[index] = nil
    nowNumber[index] = nil
    A316_nowNumber[index] = nil
end

local function A316_Skill()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A316_Timers)
    local unit = Tower_ALL[index]
    A316_nowNumber[index] = A316_nowNumber[index] + 1
    local number = (GetUnitAbilityLevel(unit, GetId('A316')) + 9) * 4
    if(nil == unit or number < A316_nowNumber[index]) then
        A316_Skill_Clear(index)
        return
    end
    --减下冷却，这个技能无法最开始就减冷却，就在0.5秒后减，多减个0.5秒。
    if(10 == A316_nowNumber[index] and Has_A_Item(unit))then
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A316')), 1, 11.5)
    end
    A316_Skill_Point(A316_point[index], unit, nowNumber[index])
end

function A316_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    A316_nowNumber[index] = 0
    nowNumber[index] = {}
    local time = GetUnitAbilityLevel(unit, GetId('A316')) * 0.2 + 2.8
    local timer = CreateTimer()
    local scale = 1.2
    if(Has_A_Item(unit)) then
        scale = 1.5
    end
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G110')) then
        CreateEffAtLoc("P009.mdx", skillTarLoc, time, scale) 
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H071'))then
        CreateEffAtLoc("chronospher_fx_mediumq.mdx", skillTarLoc, time, scale) 
    end
    TimerStart(timer, 0.05, true, A316_Skill)
    A316_point[index] = skillTarLoc
    A316_Timers[index] = timer


    --IssuePointOrderLoc( unit, "attack", skillTarLoc )
end