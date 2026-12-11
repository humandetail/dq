local japi = require "jass.japi"
local A115_DefUnit = {}
local A115_Unit = {}
local A115_Timer = {}
local A115_Count = {}

local A115_LifeTimer = {} 
local A115_LifeNum = {} 
function A115_ADD_Damge(unit,defUnit)
    local index = IsInTable(defUnit, A115_DefUnit)
    if(-1 == index)
    then
        index = AddArrAny(A115_DefUnit, defUnit)
    end

    local count = 6
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G103')) then
            CreateEffByUnit("Hero_SacredWarrior_N2S_R_Born.mdx", defUnit, "overhead", count)
        else
            CreateEffByUnit("Abilities\\Spells\\Other\\BreathOfFire\\BreathOfFireDamage.mdl", defUnit, "overhead", count)
        end
    end
    local timer = CreateTimer()
    TimerStart(timer, 2, true, A115_time_Loop)
    local timerArr = A115_Timer[index]
    local coutArr = A115_Count[index]
    local unitArr = A115_Unit[index]
    if(nil == timerArr) then
        timerArr = {}
    end
    if(nil == coutArr) then
        coutArr = {}
    end
    if(nil == unitArr) then
        unitArr = {}
    end
    AddArrAny(timerArr, timer)
    AddArrAny(coutArr, count)
    AddArrAny(unitArr, unit)
    A115_Timer[index] = timerArr
    A115_Count[index] = coutArr
    A115_Unit[index] = unitArr
end

local function A115_LifeTimer_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A115_LifeTimer)
    local unit = Tower_ALL[index]  

    SetUnitState(unit, UNIT_STATE_LIFE,GetUnitState(unit, UNIT_STATE_LIFE) + math.floor(0.20 * GetUnitState(unit, UNIT_STATE_MAX_LIFE)))
    A115_LifeNum[index] = A115_LifeNum[index] - 1
    if(A115_LifeNum[index] <= 0)
    then
        DestroyTimer(timer)
        A115_LifeNum[index] = nil
        A115_LifeTimer[index] = nil
    end
end

function A115_Action(unit,defUnit ) 
   -- UnitRemoveAbility( defUnit, GetId("B126"))
  --[[   if (0 < GetUnitAbilityLevel(defUnit, GetId('B126'))) then
        DisplayTextToForce(GetPlayersAll(), "没有清除")
    end ]]
    if(0 < GetUnitAbilityLevel(unit, GetId('A115'))) 
    then
        A115_ADD_Damge(unit,defUnit)
    end

    local onceLife = math.floor(GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.02)
    local curLife = GetUnitState(unit, UNIT_STATE_LIFE)
    if(curLife < onceLife * 5)
    then
        local index = IsInTable(unit, Tower_ALL)
        if(-1 == index) then
            return
        end
        local timer = A115_LifeTimer[index]
        if(nil ~= timer) then
            return
        end
        timer = CreateTimer()
        local number = 8
        TimerStart(timer, 1, true, A115_LifeTimer_Loop)
        A115_LifeTimer[index] = timer
        A115_LifeNum[index] = number
        if(true == TxShow) then
            if(GetUnitTypeId(unit) == GetId('G103')) then
                CreateEffByUnit("Hero_SacredWarrior_N2S_V_Target.mdx", unit, "chest", number)
            else
                CreateEffByUnit("HuoXueShu.mdx", unit, "chest", number)
            end
        end
    else
        curLife = curLife - onceLife
        SetUnitState(unit, UNIT_STATE_LIFE,curLife)
    end
end

function A115_time_Loop()
    local timer = GetExpiredTimer()
    local timerArr = nil
    local defUnitIndex = 0
    local timerIndex = 0
    for i,v in pairs(A115_Timer) do
        timerArr = A115_Timer[i]
        timerIndex = IsInTable(timer, timerArr)
        if(-1 ~= timerIndex) then
            defUnitIndex = i
            break
        end
    end
    if(0 == defUnitIndex) then
        return
    end
    local defUnit = A115_DefUnit[defUnitIndex]
    local unit = A115_Unit[defUnitIndex][timerIndex]
    local count = A115_Count[defUnitIndex][timerIndex]
    if(nil ~= unit and nil ~= defUnit) then
        local level = GetUnitAbilityLevel(unit, GetId('A115'))
        --神灵A杖
        if(Has_A_Item(unit)) then
            SetRealDamage(unit, defUnit, 300 * level)
        else
            SetMagicDamage( unit, defUnit, 300 * level )
        end
    end
    count = count - 2
    A115_Count[defUnitIndex][timerIndex] = count
    if(count <= 0)then
        DestroyTimer(timer)
        A115_Count[defUnitIndex][timerIndex] = nil
        A115_Timer[defUnitIndex][timerIndex] = nil
        A115_Unit[defUnitIndex][timerIndex] = nil
    end
end