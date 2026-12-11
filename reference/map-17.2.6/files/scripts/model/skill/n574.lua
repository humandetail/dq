local N574_Damage = {}
local N574_Unit = {}
local japi = require "jass.japi"
function N574_Action(defUnit)
    local damage = japi.GetEventDamage(0)
    if(0 == damage) then
        return
    end
    local index = IsInTable(defUnit, N574_Unit)
    if(-1 ~= index and GetUnitState(defUnit, UNIT_STATE_LIFE) < damage) then
        N574_Unit[index] = nil
        N574_Damage[index] = 0
        return
    end
    if(-1 == index) then
        index = AddArrAny(N574_Unit, defUnit)
        N574_Damage[index] = 0
    end
    N574_Damage[index] = N574_Damage[index] + damage
    if(20000 < N574_Damage[index]) then
        N574_Damage[index] = 0
        UnitRemoveBuffs( defUnit, false, true )
        --CreateEffByUnit("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", defUnit, "head", 1, 1)
    end
end