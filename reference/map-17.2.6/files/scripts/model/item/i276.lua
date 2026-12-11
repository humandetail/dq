local i276_Damage = {}
local i276_Timer = {}
i276_DefUnit = {}

local function i276_Timer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i276_Timer)
    local defUnit = i276_DefUnit[index]
    local Damage = i276_Damage[index]
    --判断敌方单位是否死亡
    if ( nil ~= defUnit and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        SetUnitState(defUnit, UNIT_STATE_LIFE, GetUnitState(defUnit, UNIT_STATE_LIFE) + Damage * 0.8)
    end
    DestroyTimer(timer)
    i276_Timer[index] = nil
    i276_Damage[index] = nil
    i276_DefUnit[index] = nil
end

function i276_Action(defUnit)
    local flag = 0.4
    if(2 == Game_Mode) then
        flag = 0.1
    end
    --单位受到的伤害
    local Damage = GetUnitState(defUnit, UNIT_STATE_LIFE) * flag
    SetUnitState(defUnit, UNIT_STATE_LIFE, GetUnitState(defUnit, UNIT_STATE_LIFE) - Damage)
    CreateEffByUnit("Abilities\\Spells\\Items\\AIta\\CrystalBallCaster.mdl", defUnit, "overhead", 6)
    local index = AddArrAny(i276_DefUnit, defUnit)
    local timer = CreateTimer()
    TimerStart(timer, 6, false, i276_Timer_Over)
    i276_Damage[index] = Damage
    i276_Timer[index] = timer
end

