local japi = require "jass.japi"
function i267_Action( )
    local damage = japi.GetEventDamage(0)
    local attacker = GetEventDamageSource()
    if(0 < GetUnitAbilityLevel(attacker, GetId('T085'))) then
        return
    end
    local defNum = GetUnitState(GetTriggerUnit(), ConvertUnitState(0x20))
    local Subdef = defNum * 0.35
    local damage = japi.GetEventDamage(0)
    if(Subdef > defNum) then
        Subdef = defNum
    end
    if(0 > Subdef) then
        Subdef = 0
    end
    if(2 == Game_Mode) then
        Subdef = Subdef / 2
    end 
    if(0 < GetUnitAbilityLevel(attacker, GetId('A026'))) then
        Subdef = Subdef / 2
    end
    damage = damage + damage * 0.007 * Subdef
    japi.EXSetEventDamage(damage)
end