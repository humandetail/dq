local A171_nowNumber = {}
local A171_Timers = {}
local A171_TarLoc = {}
local nowNumber = {}

local function A171_GetDamage(unit)
    local lv = GetUnitAbilityLevel(unit, GetId('A171'))
    local dmg = 0
    local flag = 2
    if 1 == lv then
        dmg = 1000
    elseif 2 == lv then
        dmg = 1100
    elseif 3 == lv then
        dmg = 1200
    elseif 4 == lv then
        dmg = 1300
    elseif 5 == lv then
        dmg = 1400
    elseif 6 == lv then
        dmg = 1500
    end
    dmg = dmg + GetHeroInt(unit, false) * lv
    return dmg
end

local function A171_Skill_Point(point, unit, tarUnitArr)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 200, null)
    local defUnit
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T183', 1, 1 )
    SetUnitUserData(temp, GetUnitUserData(unit))  
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11)) and IsInTable(defUnit, tarUnitArr) == -1 ) then
            IssueTargetOrder( temp, "thunderbolt", defUnit )
            SetMagicDamage(unit, defUnit, A171_GetDamage(unit))
            AddArrAny(tarUnitArr, defUnit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
end

local function A171_Skill_Clear(index)
    local timer = A171_Timers[index]
    if(nil ~= timer) then
       DestroyTimer(timer)
    end
    A171_Timers[index] = nil
    nowNumber[index] = nil
    A171_nowNumber[index] = nil
    A171_TarLoc[index] = nil
end

local function A171_Skill()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A171_Timers)
    local unit = Tower_ALL[index]
    A171_nowNumber[index] = A171_nowNumber[index] + 1
    if(nil == unit or 6 < A171_nowNumber[index]) then
        A171_Skill_Clear(index)
        return
    end
    local pointArr = A171_TarLoc[index]
    for i,v in pairs(pointArr) do
        A171_Skill_Point(v, unit, nowNumber[index])
    end
    --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..#pointArr)
end

function A171_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    A171_Skill_Clear(index)
    A171_nowNumber[index] = 0
    nowNumber[index] = {}
    local timer = CreateTimer()
    local pointArr = {}
    local loc_x
    local loc_y
    local pointNext
    local point = GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    for i = 1, 7, 1 do
        loc_x = GetUnitX(unit) + i * 220 * Cos(math.rad(angle))
        loc_y = GetUnitY(unit) + i * 220 * Sin(math.rad(angle))
        pointNext = Location(loc_x,loc_y)
        AddArrAny(pointArr, pointNext)
        if(true == TxShow) then
            if(GetUnitTypeId(unit) == GetId('G095')) then
                CreateEffAtLoc("Hero_TwinHeadDragon_N1S_T_Boom.mdx", pointNext, 0.5, 1) 
                CreateEffAtLoc("Hero_TwinHeadDragon_N1S_T_Ice.mdx", pointNext, 0.5, 1) 
                CreateEffAtLoc("Hero_TwinHeadDragon_N1S_T_Target.mdx", pointNext, 2.5, 1)
            else
                CreateEffAtLoc("Doodads\\Icecrown\\Rocks\\Icecrown_Crystal\\Icecrown_Crystal7.mdl", pointNext, 0.5, 1) 
                CreateEffAtLoc("icenova.mdx", pointNext, 2, 1) 
            end
        end
    end
    A171_TarLoc[index] = pointArr
    A171_Timers[index] = timer
    TimerStart(timer, 0.5, true, A171_Skill)
end

