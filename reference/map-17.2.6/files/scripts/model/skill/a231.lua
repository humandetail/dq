--伤害值
local A231_damage = {}
--计时器
local A231_timer = {}
local A231_timer2 = {}

local function A231_Timer_End(index)
    local timer = A231_timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    A231_damage[index] = 0
    A231_timer[index] = nil
    A231_damage[index] = nil
end

local function A231_Timer2_End(index)
    local timer2 = A231_timer2[index]
    if nil ~= timer2 then
        DestroyTimer(timer2)
    end
    A231_timer2[index] = nil
end

--开始计算伤害
local function A231_b_damage()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A231_timer)
    local unit = Tower_ALL[index]
    local damage = A231_damage[index]
    local skillLv = GetUnitAbilityLevel(unit, GetId('A231'))
    -- --伤害设定
    damage = damage * skillLv * 0.12

    local eff = "Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayDamage.mdl"
    if(GetUnitTypeId(unit) == GetId('G083')) then
        eff = "AZ_D076.mdx"
    end
    --DisplayTextToForce(GetPlayersAll(), "折射前："..damage)
    local unit_x = GetUnitX(unit)
    local unit_y = GetUnitY(unit)
    local unitL = CreateGroup()
    local Distance
    local Distance_def
    local damage_def
    GroupEnumUnitsInRange(unitL, unit_x, unit_y, 900, null)
    for _ in _loop_() do
        defUnit_l = FirstOfGroup(unitL)
        if (nil == defUnit_l) then break end
            GroupRemoveUnit(unitL, defUnit_l) 
        if IsUnitOwnedByPlayer(defUnit_l, Player(11)) and 0 < GetUnitState(defUnit_l, UNIT_STATE_LIFE) and defUnit_l ~= defUnit then
            Distance = GetDistance(unit, defUnit_l )
            --三段伤害
            -- if 300 <= Distance then
            --     damage = damage * 2
            -- elseif 600 <= Distance then
            --     damage = damage * 1 
            -- elseif 900 <= Distance then
            --     damage = damage * 0.5
            -- end
            --距离伤害
            damage_def = (1000 - Distance) / 1000 * damage
            damage_def = R2I(damage_def)
            SetRealDamage( unit, defUnit_l, damage_def )
            CreateEffByUnit(eff, defUnit_l, "overhand", 0.5)
            --DisplayTextToForce(GetPlayersAll(), "折射伤害："..damage_def)
        end
    end
    GroupClear(unitL)
    DestroyGroup(unitL)

    A231_Timer_End(index)
end

local function A231_special_effects()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A231_timer2)
    local unit = Tower_ALL[index]
    if(GetUnitTypeId(unit) == GetId('G079')) then
        CreateEffByUnit("Moon_zhaliequan_01.mdx", unit, "chest", 0.5)
    end
    A231_Timer2_End(index)
end

function A231_Action(unit)
    --DisplayTextToForce(GetPlayersAll(), "触发开启")
    local index = GetUnitUserData(unit)
    local timer = A231_timer[index]
    if nil ~= timer then
        A231_Timer_End(index)
    end
    local timer2 = A231_timer2[index]
    if nil ~= timer2 then
        A231_Timer2_End(index)
    end
    timer = CreateTimer()
    timer2 = CreateTimer()
    if nil == A231_damage[index] then
        A231_damage[index] = 0
    end
    local damage = A231_damage[index]
    if(GetUnitTypeId(unit) == GetId('G079')) then
        CreateEffByUnit("Moon_longyue_01.mdx", unit, "overhand", 1)
    elseif (GetUnitTypeId(unit) == GetId('G083')) then
        CreateEffByUnit("AZ_D075_1.MDX", unit, "overhand", 4)
        CreateEffByUnit("AZ_D075_2.mdx", unit, "orign", 4)
    end
    --DisplayTextToForce(GetPlayersAll(), "伤害清零："..damage)
    TimerStart(timer2, 3.5, false, A231_special_effects)
    A231_timer2[index] = timer2
    TimerStart(timer, 4, false, A231_b_damage)
    A231_timer[index] = timer
end

function A231_damage_Ref(attacker,damage)
    local index = GetUnitUserData(attacker)
    if nil ~= A231_timer[index] then
        A231_damage[index] = A231_damage[index] + R2I(damage)
    end
end
