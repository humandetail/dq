I219_Timers = {}
I219_defUnit = {}
I219_Damage = {}
I219_Unit = {}

local I219_Timer_Attack = {}
local function IssueTargetAttackTime()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, I219_Timer_Attack)
    local unit = I219_Unit[index]
    local defUnit = I219_defUnit[index]
    IssueTargetOrder( unit, "attack", defUnit )
    DestroyTimer(timer)
    I219_Timer_Attack[index] = nil
end

function i219_Action(unit,defUnit )
    --local index = IsInTable(skillunit, Tower_ALL)
    local index

    index = IsInTable(defUnit, I219_defUnit)
    if(-1 == index)then
        index = AddArrAny(I219_defUnit,defUnit)
    end
    local timer = I219_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 5, false, i219_time_end)
    I219_Timers[index] = timer
    -- 以下注掉的判断是判定紫苑是否无限刷新持续时间且伤害是否叠加的
    -- if(I219_Damage[index] == nil) then
    I219_Damage[index] = 0
    I219_Unit[index] = unit
    --end 
    --DisplayTextToForce(GetPlayersAll(), "打击了"..111)  
    if(defUnit ~= nil and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE))
    then
        local timer_Attack = CreateTimer()
        TimerStart(timer_Attack, 0.1, false, IssueTargetAttackTime)
        I219_Timer_Attack[index] = timer_Attack
    end
end

function i219_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, I219_Timers)
    local defUnit = I219_defUnit[index]
    --紫苑是30%法术伤害
    local damage = I219_Damage[index]*0.3
    local unit = I219_Unit[index]
    if(nil ~= defUnit and nil~= damage and 0 < damage) then
        --紫苑改成了神圣伤害
        SetRealDamage(unit, defUnit, damage)
        --SetMagicDamage( unit, defUnit, damage )
        --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..damage)
        CreateTextTagByUnit(math.ceil( damage ), 0.03, defUnit)
    end
    DestroyTimer(timer)
    I219_Unit[index] = nil
    I219_defUnit[index] = nil
    I219_Timers[index] = nil
    I219_Damage[index] = nil
end

function i219_add_damage(realAtker,defUnit,damage)
    local index = IsInTable(defUnit, I219_defUnit)
    --紫苑的加成伤害只会计算来自自己的
    if (GetOwningPlayer(realAtker) == GetOwningPlayer(I219_Unit[index])) then
        if(I219_Damage[index] == nil) then
            I219_Damage[index] = damage
        else
            I219_Damage[index] = damage + I219_Damage[index]
        end
    end
   -- DisplayTextToForce(GetPlayersAll(), "紫苑增伤"..I219_Damage[index])
end 