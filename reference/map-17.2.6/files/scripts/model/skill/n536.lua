local N536_Damage = {}
local N536_Unit = {}
local japi = require "jass.japi"
function N536_Action(defUnit)
    local damage = japi.GetEventDamage(0)
    if(0 == damage) then
        return
    end
    local index = IsInTable(defUnit, N536_Unit)
    if(-1 ~= index and GetUnitState(defUnit, UNIT_STATE_LIFE) < damage) then
        N536_Unit[index] = nil
        N536_Damage[index] = 0
        return
    end
    if(-1 == index) then
        index = AddArrAny(N536_Unit, defUnit)
        N536_Damage[index] = 0
    end
    N536_Damage[index] = N536_Damage[index] + damage
    local damageMaxCount = GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) * 0.1
    if(damageMaxCount < N536_Damage[index]) then
        N536_Damage[index] = 0
        UnitRemoveBuffs( defUnit, false, true )
        PauseUnit( defUnit, false )
        SetUnitFlyHeight( defUnit, GetUnitDefaultFlyHeight(defUnit), 0.00 )
        CreateEffByUnit("Abilities\\Spells\\Items\\AIvi\\AIviTarget.mdl", defUnit, "origin", 1, 1)
    end
end