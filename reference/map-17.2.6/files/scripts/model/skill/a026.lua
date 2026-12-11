local japi = require "jass.japi"

function A026_study(skillUnit)
    local HeroAgi = GetHeroAgi(skillUnit, false)
    SetHeroAgi( skillUnit, HeroAgi + 20, true )
end

function A026_Action( )
    local damage = japi.GetEventDamage(0)
    local attacker = GetEventDamageSource()
    local level = GetUnitAbilityLevel(attacker, GetId('A026'))
    local defNum = GetUnitState(GetTriggerUnit(), ConvertUnitState(0x20))
    --DisplayTextToForce(GetPlayersAll(), "护甲："..defNum)
    local Subdef = 0
    if(1 == level) then
        Subdef = defNum * 0.05
    elseif (2 == level) then
        Subdef = defNum * 0.1
    elseif (3 == level) then
        Subdef = defNum * 0.15
    elseif (4 == level) then
        Subdef = defNum * 0.2
    elseif (5 == level) then
        Subdef = defNum * 0.25
    elseif (6 == level) then
        Subdef = defNum * 0.3
    else    
        Subdef = 0
    end
    if(0 == Subdef) then
        return
    end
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
    damage = damage + damage * 0.007 * Subdef
    japi.EXSetEventDamage(damage)
end