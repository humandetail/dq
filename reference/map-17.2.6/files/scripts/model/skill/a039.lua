
function A039_Action(attacker)
    local defUnit = GetTriggerUnit()
    local HeroStr = GetHeroStr(attacker, true)
    local HeroAgi = GetHeroAgi(attacker, true)
    local HeroInt = GetHeroInt(attacker, true)
    local level = GetUnitAbilityLevel(attacker, GetId('A039'))
    local flag = 0
    if(1 == level) then
        flag = 0.2
    elseif (2 == level) then
        flag = 0.4
    elseif (3 == level) then
        flag = 0.6
    elseif (4 == level) then
        flag = 0.8
    elseif (5 == level) then
        flag = 1.0
    elseif (6 == level) then
        flag = 1.2
    end
    if(0 == flag) then
        return
    end
    local damage = flag * (HeroStr + HeroAgi + HeroInt)

    if(IsUnitIllusion(attacker)) then
        damage = damage * 0.2
    end

    SetRealDamage(attacker, defUnit, damage)
    if(true == TxShow) then
        local effName = "Abilities\\Spells\\Human\\ManaFlare\\ManaFlareTarget.mdl"
        if(GetUnitTypeId(attacker) == GetId('G051')) then
            effName = "XiaoYuRenAtt.mdx"
        end
        CreateEffByUnit(effName, defUnit, "overhead", 1)
    end
end