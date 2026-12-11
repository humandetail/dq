local N579_Damage = {}
local N579_Unit = {}
local japi = require "jass.japi"
function N579_Action(defUnit)
    local damage = japi.GetEventDamage(0)
    if(0 == damage) then
        return
    end
    local index = IsInTable(defUnit, N579_Unit)
    if(-1 ~= index and GetUnitState(defUnit, UNIT_STATE_LIFE) < damage) then
        N579_Unit[index] = nil
        N579_Damage[index] = 0
        return
    end
    if(-1 == index) then
        index = AddArrAny(N579_Unit, defUnit)
        N579_Damage[index] = 0
    end
    N579_Damage[index] = N579_Damage[index] + damage
    local damageMaxCount = GetUnitState(defUnit, UNIT_STATE_MAX_LIFE) * 0.3
    if(damageMaxCount < N579_Damage[index]) then
        N579_Damage[index] = 0
        PauseUnit( defUnit, false )
        UnitRemoveBuffs( defUnit, false, true )
        CreateEffByUnit("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", defUnit, "head", 1, 1)
    end
end