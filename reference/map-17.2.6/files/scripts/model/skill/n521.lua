local japi = require "jass.japi"
N521_Unit = {}
N521_Timer = {}
N521_Count = {}
N521_Eff = {}
local Sumtime = 6
function N521_Action(attacker, defUnit)
    local index = AddArrAny(N521_Unit, defUnit)
    --被秒杀
    if(GetUnitTypeId(attacker) == GetId('q025')) then
        N521_Time_End(index)
        return
    end
    japi.EXSetEventDamage(0)
    IssueImmediateOrder( defUnit, "taunt" )
    SetUnitVertexColor(defUnit, 255, 255, 255, 100)
    UnitRemoveAbility( defUnit, GetId('N521') )
    local timer = CreateTimer()
    N521_Count[index] = Sumtime
    N521_Eff[index] = CreateEffByUnit("Abilities\\Spells\\NightElf\\Barkskin\\BarkSkinTarget.mdl", defUnit, "overhead", Sumtime)
    N521_Timer[index] = timer
    TimerStart(timer, 1, true, N521_time)
    --DisplayTextToForce(GetPlayersAll(), "薄葬")
end

function N521_time()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N521_Timer)
    local defUnit = N521_Unit[index]
    if(nil == defUnit or IsUnitType(defUnit, UNIT_TYPE_DEAD)) then
        N521_Time_End(index)
        return
    end
    
    N521_Count[index] = N521_Count[index] - 1
    if(0 >= N521_Count[index]) then
        N521_Time_End(index)
        return
    end
    local text = CreateTextTag()
    SetTextTagPermanent( text, false )
    SetTextTagText(text, "" .. N521_Count[index], 0.04)
    SetTextTagPosUnit(text, defUnit, -50)
    local x_sped = 0
    local y_sped = 0.05
    SetTextTagVelocity( text, x_sped, y_sped )
    SetTextTagLifespan( text, 1 )
    SetTextTagColor(text, PercentTo255(255), PercentTo255(241), PercentTo255(255), PercentTo255(100))
end

function N521_Time_End(index)
    local timer = N521_Timer[index]
    local defUnit = N521_Unit[index]
    local eff = N521_Eff[index]
    if(nil ~= eff) then
        DestroyEffect(eff)
    end
    if(nil ~= defUnit) then
        SetUnitVertexColor(defUnit, 255, 255, 255, 255)
    end
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    N521_Unit[index] = nil
    N521_Timer[index] = nil
    N521_Eff[index] = nil
    N521_Count[index] = 0
end