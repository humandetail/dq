local A151_Damage = {}
local A151_Timer = {}
local A151_DefUnit = {}
--马甲函数
function A151_Action(unit,defUnit)
    local index = IsInTable(unit, Tower_ALL)
    local point =  GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T105', 1, 1 ,"q032")
    SetUnitUserData(temp, index)  
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end

--伤害扣除函数
function A151_A_Damage(unit,defUnit)
    local index = IsInTable(unit, Tower_ALL)
    local flag = 0.5
    if(2 == Game_Mode) then
        flag = 0.2
    end
    --单位受到的伤害
    local Damage = GetUnitState(defUnit, UNIT_STATE_LIFE) * flag
    SetUnitState(defUnit, UNIT_STATE_LIFE, GetUnitState(defUnit, UNIT_STATE_LIFE) - Damage)
    CreateEffByUnit("Abilities\\Spells\\Items\\AIso\\AIsoTarget.mdl", defUnit, "overhead", 3)
    -- DisplayTextToAll("Damage开始" .. Damage,10)
    local timer = CreateTimer()
    TimerStart(timer, 6, false, A151_Timer_Over)
    A151_Damage[index] = Damage
    A151_Timer[index] = timer
    A151_DefUnit[index] = defUnit
end

function A151_Timer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A151_Timer)
    local defUnit = A151_DefUnit[index]
    local Damage = A151_Damage[index]
    --判断敌方单位是否死亡
    if ( nil ~= defUnit and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        SetUnitState(defUnit, UNIT_STATE_LIFE, GetUnitState(defUnit, UNIT_STATE_LIFE) + Damage * 0.7)
        -- DisplayTextToAll("Damage里面" .. Damage,10)
    end
    -- DisplayTextToAll("Damage" .. Damage,10)
    DestroyTimer(timer)
    A151_Timer[index] = nil
    A151_Damage[index] = nil
    A151_DefUnit[index] = nil
end