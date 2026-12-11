local A315_timers = {}
local A315_units = {}

local function A315_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A315_timers)
    if(-1 ~= index and nil ~= A315_units[index])
    then
        local unit = A315_units[index]
        --设置单位动画播放速度
        SetUnitTimeScale(unit, 1)
        --继续单位
        PauseUnit( unit, false )
        --删除技能
        UnitRemoveAbility( unit, GetId('J104'))
        A315_timers[index] = nil
        A315_units[index] = nil
    end
    DestroyTimer(timer)
end

function A315_Action(unit,defUnit)
    if(0 >= GetUnitState(defUnit, UNIT_STATE_LIFE)) 
    then
        return
    end
    --设置单位动画播放速度
    SetUnitTimeScale(defUnit, 0)
    --暂停单位
    PauseUnit( defUnit, true )
    --给个技能
    UnitAddAbility( defUnit, GetId("J104") )
    UnitMakeAbilityPermanent( defUnit, true, GetId("J104") )
    --给一个暂停特效
    CreateEffByUnit("Abilities\\Spells\\Undead\\AbsorbMana\\AbsorbManaBirthMissile.mdl", defUnit, "head", 1.5, 2)
    local i = 1
    while(nil ~= A315_units[i] and 0 < GetUnitState(A315_units[i], UNIT_STATE_LIFE))
    do
        i = i + 1
    end
    local timer = CreateTimer()
    TimerStart(timer, 1.5, false, A315_time_end)
    A315_timers[i] = timer
    A315_units[i] = defUnit
end

function A315_Get_probability(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A315'))
    if(1 == level)
    then
        return 15
    elseif(2 == level)
    then
        return 17
    elseif(3 == level)
    then
        return 19
    elseif(4 == level)
    then
        return 21
    elseif(5 == level)
    then
        return 23
    elseif(6 == level)
    then
        return 25
    else
        return 0
    end
end
