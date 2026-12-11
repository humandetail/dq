local japi = require "jass.japi"
function A244_Action(  )
    local damage = japi.GetEventDamage(0)
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local HeroAgi = GetHeroAgi(attacker, true)
    local level = GetUnitAbilityLevel(attacker, GetId('A244'))
    local range = GetUnitState(attacker, ConvertUnitState(0x16))
    local rangeFlag = 800
    local flag = 0
    if(1 == level) then
        flag = 3
    elseif (2 == level) then
        flag = 4
    elseif (3 == level) then
        flag = 5
    elseif (4 == level) then
        flag = 6
    elseif (5 == level) then
        flag = 7
    elseif (6 == level) then
        flag = 8
    else
        flag = 0
    end
    if(0 == flag) then
        return
    end 
    flag = range/rangeFlag * flag
    local effName = "XiaoYuRenAtt.mdx"
    local newDamage = HeroAgi * flag
    if(IsUnitIllusion(attacker)) then
        newDamage = newDamage * 0.4
    end
  --  DisplayTextToForce(GetPlayersAll(),newDamage)
    SetRealDamage( attacker, defUnit, R2I(newDamage) )
    if(true == TxShow) then
        CreateEffByUnit(effName, defUnit, "overhead", 0.2)
    end
end

function A244_Get_probability()
    return GetRandomInt(0, 100) < 50
end