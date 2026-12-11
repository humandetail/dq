local japi = require "jass.japi"
function N516_Action( )
    local defUnit = GetTriggerUnit()
    local damage = japi.GetEventDamage(0)
    local nowPre = damage / GetUnitState(defUnit, UNIT_STATE_MAX_LIFE)
    local curSpeed = GetUnitMoveSpeed(defUnit)
    local flag =  300 * nowPre
    flag = math.floor(flag)
    if(600 < curSpeed + flag) then
        return
    end
    SetUnitMoveSpeed(defUnit, curSpeed + flag)
end