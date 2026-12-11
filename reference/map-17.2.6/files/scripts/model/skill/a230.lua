--本体计时器
local A230_Timer_Cd = {}
--幻象计时器
local A230_Illusion_Timer = {}
--幻象的表
local A230_Illusion_Arr = {}

local function A230_Action(realAtker,attacker, defUnit)
    local skillLv = GetUnitAbilityLevel(realAtker, GetId('A230'))
    local agi = GetHeroAgi(realAtker,true) 
    --伤害
    local rate = 0
    if 6 == skillLv then
        rate = 8
    elseif 5 == skillLv then
        rate = 6
    elseif 4 == skillLv then
        rate = 4
    elseif 3 == skillLv then
        rate = 2
    elseif 2 == skillLv then
        rate = 0
    elseif 1 == skillLv then
        rate = 0
    else
        return  
    end
    local damage = (120 * skillLv) + agi * rate
    local unit_number = 0
    local def_x = GetUnitX(defUnit)
    local def_y = GetUnitY(defUnit)
    local defUnit_l
    local unitL = CreateGroup()
    GroupEnumUnitsInRange(unitL, def_x, def_y, 150, null)
    for _ in _loop_() do
        defUnit_l = FirstOfGroup(unitL)
        if (nil == defUnit_l) then break end
        GroupRemoveUnit(unitL, defUnit_l) 
        if IsUnitOwnedByPlayer(defUnit_l, Player(11)) and 0 < GetUnitState(defUnit_l, UNIT_STATE_LIFE) and defUnit_l ~= defUnit then
            unit_number = 1
            break
        end
    end
    GroupClear(unitL)
    DestroyGroup(unitL)
    
    if GetUnitTypeId(defUnit) == GetId('mBOS') then
        damage = damage * 0.01
    end
    
    local eff = "Abilities\\Spells\\Undead\\DeathandDecay\\DeathandDecayTarget.mdl"
    if GetUnitTypeId(realAtker) == GetId('G079') then
        eff = "Moon_sanxing_01.mdx"
    elseif GetUnitTypeId(realAtker) == GetId('G083') then
        eff = "AZ_D076.mdx"
    end
    --触发伤害
    if 0 < unit_number then
        SetPhyDamage( attacker, defUnit, damage )
    else
        CreateEffByUnit(eff, defUnit, "overhand", 0.5)
        SetRealDamage( attacker, defUnit, damage )
    end
end

local function A230_timer_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A230_Timer_Cd)
    DestroyTimer(timer)
    A230_Timer_Cd[index] = nil
    -- DisplayTextToForce(GetPlayersAll(), "本体计时器结束")
end

local function A230_Illusion_timer_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A230_Illusion_Timer)
    DestroyTimer(timer)
    A230_Illusion_Timer[index] = nil
    -- DisplayTextToForce(GetPlayersAll(), "幻象计时器结束")
end

function A230_Attack(realAtker,attacker,defUnit)
    local index_a230 
    local flag_A230 = 1
    if IsUnitIllusion(attacker) or realAtker ~= attacker then
        index_a230 = IsInTable(attacker, A230_Illusion_Arr)
        flag_A230 = 2
        -- DisplayTextToForce(GetPlayersAll(), "幻象的id"..index_a230)
    else
        index_a230 = GetUnitUserData(attacker)
        -- DisplayTextToForce(GetPlayersAll(), "本体的id"..index_a230)
        flag_A230 = 1
    end
    if -1 == index_a230 then
        return
    end
    local timer
    if 2 == flag_A230 then
        timer = A230_Illusion_Timer[index_a230]
    else 
        timer = A230_Timer_Cd[index_a230]
    end
    if nil ~= timer then
        return
    end
    timer = CreateTimer()
    if 2 == flag_A230 then
        A230_Illusion_Timer[index_a230] = timer
        TimerStart(timer, 1, false, A230_Illusion_timer_end)
        --DisplayTextToForce(GetPlayersAll(), "幻象")
    else
        A230_Timer_Cd[index_a230] = timer
        TimerStart(timer, 0.6, false, A230_timer_end)
        --DisplayTextToForce(GetPlayersAll(), "本体")
    end
    A230_Action(realAtker,attacker,defUnit)
end

function A230_Add_Arr(tempUnit)
    if(-1 == IsInTable(tempUnit, A230_Illusion_Arr)) then
        AddArrAny(A230_Illusion_Arr,tempUnit)
    end
end
--幻象消失清除
function A230_Remove_Arr(tempUnit)
    local index = IsInTable(tempUnit, A230_Illusion_Arr)
    if(-1 ~= index) then
        A230_Illusion_Arr[index] = nil
    end
end
