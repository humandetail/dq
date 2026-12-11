local A045_Units = {}
local A045_Timers = {}
local A045_AllTimers = {}

local function A045_getDamage(skillUnit)
    local level = GetUnitAbilityLevel(skillUnit, GetId('A045'))
    local atk = GetUnitState(skillUnit, ConvertUnitState(0x12)) + GetUnitState(skillUnit, ConvertUnitState(0x13))
    atk = atk * 1.5
    local damage = 0
    if(1 == level) then
        damage =  297 + atk
    elseif (2 == level) then
        damage =  338 + atk
    elseif (3 == level) then
        damage = 389 + atk
    elseif (4 == level) then
        damage = 445 + atk
    elseif (5 == level) then
        damage = 534 + atk
    elseif (6 == level) then
        damage = 694 + atk
    end
    local level_A044 = GetUnitAbilityLevel(skillUnit, GetId('A044'))
    local rate = 0
    local probability = 0
    if(1 == level_A044) then
        rate = 1.15
        probability = 10
    elseif (2 == level_A044) then
        rate = 1.3
        probability = 12
    elseif (3 == level_A044) then
        rate = 1.45
        probability = 14
    elseif (4 == level_A044) then
        rate = 1.6
        probability = 16
    elseif (5 == level_A044) then
        rate = 1.75
        probability = 18
    elseif (6 == level_A044) then
        rate = 1.9
        probability = 20
    end
    -- 进入无尽或者深渊后剑圣无敌斩暴击的概率完全等价于2技能。
    -- if 1 == Game_Mode or 2 == Game_Mode then
    --     rate = rate * 2
    --     probability = probability * 2
    -- end

    --持有神杖时：无敌斩触发致命一击的概率和暴击倍数翻倍。
    if(Has_A_Item(skillUnit)) then
        rate = rate * 2
        probability = probability * 2
    end
    local ifBaoJi = 0
    if(probability >= GetRandomInt(0, 100)) then
        damage = damage * rate
        ifBaoJi = 1
    end
    return damage,ifBaoJi
end

local function A045_Attack_Unit(skillUnit,temp,unit)
    local loc = GetUnitLoc(unit)
    SetUnitPositionLoc(temp, loc)
    SetUnitFacing( temp, GetRandomInt(360) )
    local damage,ifBaoJi = A045_getDamage(skillUnit)
    --DisplayTextToForce(GetPlayersAll(), damage.."damage"..ifBaoJi)
    if(Has_A_Item(skillUnit)) then
        SetRealDamagePoint( skillUnit,0,300,GetUnitX(unit),GetUnitY(unit),damage * 2 )
        Item_Attack_Action(skillUnit, unit)
        CreateEffAtLoc("gamebaby00.MDX", loc, 0.5, 1)
    else
        SetPhyDamage( skillUnit, unit, damage )
    end
    CreateEffByUnit("Abilities\\Spells\\NightElf\\Blink\\BlinkCaster.mdl", temp, "origin", 0.8)
    if(ifBaoJi > 0) then
        CreateEffByUnit("T1941.mdx", temp, "weapon", 0.8)
    end
   -- CreateEffAtLoc("gamebaby00.MDX", loc, 0.5,1)
    SetUnitAnimation( temp, "attack" )
    
end

function A045_Action( defUnit)
    local skillUnit = GetTriggerUnit()
    local index = IsInTable(skillUnit, Tower_ALL)
    local level = GetUnitAbilityLevel(skillUnit, GetId('A045'))
    local lifeTime = 0
    if(1 == level) then
        lifeTime = 8.3
    elseif (2 == level) then
        lifeTime = 8.3
    elseif (3 == level) then
        lifeTime = 8.3
    elseif (4 == level) then
        lifeTime = 8.3
    elseif (5 == level) then
        lifeTime = 8.3
    elseif (6 == level) then
        lifeTime = 8.3
    end
    if(0 == lifeTime) then
        return
    end
    --剑圣爸爸新A帐效果
    local atkCool = GetUnitState(skillUnit, ConvertUnitState(0x25))
    local atkSpeed = GetUnitState(skillUnit, ConvertUnitState(0x51))
--[[     DisplayTextToAll("攻击间隔".. atkCool, 1)	
    DisplayTextToAll("攻击速度".. atkSpeed, 1) ]]

    local onceTime = atkCool/ atkSpeed

   -- DisplayTextToAll("攻击ONCE".. onceTime, 1)

    if(onceTime < 0.1) then
        onceTime = 0.1
    end

    local tempName = 'q002'
    if(GetUnitTypeId(skillUnit) == GetId('G040')) then
        tempName = 'q020'
    elseif(GetUnitTypeId(skillUnit) == GetId('G041')) then
        tempName = 'q021'
    end
    local temp = CreateUnit( GetOwningPlayer(skillUnit), GetId(tempName), locX, locY, 0)

    local t = A045_Units[index]
    if(nil ~= t) then
        RemoveUnit(t)
    end
    A045_Units[index] = temp
    local timer = A045_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, onceTime, true, A045_time_round)
    A045_Timers[index] = timer

    timer = A045_AllTimers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, lifeTime, false, A045_time_end)
    A045_AllTimers[index] = timer

    A045_Attack_Unit(skillUnit,temp,defUnit)
end

function A045_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A045_AllTimers)
    A045_End(index)
end

function A045_time_round( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A045_Timers)
    local skillUnit = Tower_ALL[index]
    local temp = A045_Units[index]
    if((nil == temp or 0 >= GetUnitState(temp, UNIT_STATE_LIFE)) or (nil == skillUnit or 0 >= GetUnitState(skillUnit, UNIT_STATE_LIFE)) ) then
        A045_End(index)
        return
    end
    local unit = A045_hasMon(temp)
    if(nil == unit) then
        A045_End(index)
        return
    end
    A045_Attack_Unit(skillUnit,temp,unit)
end

function A045_End( index )
    local temp = A045_Units[index]
    if(nil ~= temp) then
        RemoveUnit(temp)
    end
    DestroyTimer(A045_AllTimers[index])
    DestroyTimer(A045_Timers[index])
    A045_Units[index] = nil
    A045_Units[index] = nil
    A045_Timers[index] = nil
end
function A045_hasMon(tempUnit)
    local loc_x = GetUnitX(tempUnit)
    local loc_y = GetUnitY(tempUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)

    local unit
    local unit_arr = {}
    local i = 1
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and (IsUnitVisible(unit, GetOwningPlayer(tempUnit)))) then 
            unit_arr[i] = unit 
            i = i + 1
        end
        if (nil == unit) then break end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if(0 < #unit_arr) then
        return unit_arr[GetRandomInt( 1, #unit_arr )]
    else
        return nil
    end
end