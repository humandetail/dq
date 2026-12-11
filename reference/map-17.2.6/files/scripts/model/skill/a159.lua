local A159_Value = {}
local A159_timer = {}

function A159_Action(realAtker,defUnit,attacker)
    local index = IsInTable(realAtker, Tower_ALL)
    --获取A158，A159的技能等级
    local A158_level = GetUnitAbilityLevel(realAtker, GetId('A158'))
    local A159_level = GetUnitAbilityLevel(realAtker, GetId('A159'))
    --获取被攻击单位的法力值
    local defunit_Mana = GetUnitState(defUnit, UNIT_STATE_MANA)
    -- local A159_Agi = 0.5+A159_level*0.5
    if (6 == A159_level) then
        A159_Agi = 0.6
    elseif(5 == A159_level) then
        A159_Agi = 0.5
    elseif(4 == A159_level) then
        A159_Agi = 0.4
    elseif(3 == A159_level) then
        A159_Agi = 0.3
    elseif(2 == A159_level) then
        A159_Agi = 0.2
    elseif(1 == A159_level) then
        A159_Agi = 0.1
    end
    --如果是幻想造成的伤害敏捷增加减半
    if (realAtker ~= attacker) then
        A159_Agi = A159_Agi*0.5
    end
    --敌法师增加的敏捷值
    local value = math.floor(A158_level * 30 * A159_Agi )
    --在被攻击单位小于设定消耗的值时
    if(defunit_Mana < A158_level * 30)then
        value = math.floor(defunit_Mana * A159_Agi)
    end
    if(value <= 0) then
        return
    end
    -- DisplayTextToForce(GetPlayersAll(),"value  " .. value)
    --增加敌法的敏捷
    SetHeroAgi(realAtker,GetHeroAgi(realAtker, false) + value, true)
    --创建定时器
    local timer = CreateTimer() 
    --5秒后执行A159_End函数 
    TimerStart(timer, 5, false, A159_End)
    --将timer，与敌法师放入数组中
    local timerArr = A159_timer[index]
    local valueArr = A159_Value[index]
    if(nil == timerArr) then
        timerArr = {}
    end
    if(nil == valueArr) then
        valueArr = {}
    end
    AddArrAny(timerArr, timer)
    AddArrAny(valueArr, value)
    A159_timer[index] = timerArr
    A159_Value[index] = valueArr
    -- DisplayTextToForce(GetPlayersAll(),"A159_Value[index][A111]  " .. A111)
end

--扣除敏捷函数
function A159_End()
    --获取结束的定时器
    local timer = GetExpiredTimer()
    local timerArr = nil
    local heroIndex = 0
    local timerIndex = 0
    for i,v in pairs(A159_timer) do
        timerArr = A159_timer[i]
        timerIndex = IsInTable(timer, timerArr)
        if(-1 ~= timerIndex) then
            heroIndex = i
            break
        end
    end
    if(0 == heroIndex) then
        return
    end
    local unit = Tower_ALL[heroIndex]
    -- DisplayTextToForce(GetPlayersAll(), "timerIndex:  " .. timerIndex .. "heroIndex:  " .. heroIndex)
    local value = A159_Value[heroIndex][timerIndex]
    --扣除敏捷值
    if(nil ~= unit) then
        SetHeroAgi(unit,GetHeroAgi(unit, false) - value, true)
    end
    --摧毁定时器
    DestroyTimer(timer)
    --清空数组
    A159_Value[heroIndex][timerIndex] = nil
    A159_timer[heroIndex][timerIndex] = nil
end

