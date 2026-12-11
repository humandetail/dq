local A116_Timers = {}

function A116_Study(unit)
    if(GetUnitAbilityLevel(unit, GetId('A116')) == 1)
    then
        local index = IsInTable(unit, Tower_ALL)
        local timer = A116_Timers[inedx]
        if(timer ~= nil) then 
            DestroyTimer(timer)
        end
        timer = CreateTimer()
        A116_Timers[index] = timer
        TimerStart(timer, 1, true, A116_time_loop) 
        
        UnitAddAbility(unit,GetId("T083"))
        UnitMakeAbilityPermanent( unit, true, GetId("T083") )
    end
end

function A116_time_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A116_Timers)
    local unit = Tower_ALL[index]
    local skillLv_A116 = GetUnitAbilityLevel(unit, GetId("A116"))
    local maxLv = 1
    if(skillLv_A116 == 6)
    then
        maxLv = 20
    elseif(skillLv_A116 == 5)
    then
        maxLv = 17
    elseif(skillLv_A116 == 4)
    then
        maxLv = 13
    elseif(skillLv_A116 == 3)
    then
        maxLv = 10
    elseif(skillLv_A116 == 2)
    then
        maxLv = 7
    elseif(skillLv_A116 == 1)
    then
        maxLv = 3
    end
    local num = GetNumDecimal((GetUnitState(unit, UNIT_STATE_MAX_LIFE) - GetUnitState(unit, UNIT_STATE_LIFE))/ GetUnitState(unit, UNIT_STATE_MAX_LIFE), 3)
    if 0.9 < num then
        num = 0.9
    end
    local skillLv = math.ceil(num * maxLv)   
    --local skillLv = math.ceil((GetUnitState(unit, UNIT_STATE_MAX_LIFE) - GetUnitState(unit, UNIT_STATE_LIFE)) * GetUnitAbilityLevel(unit, GetId("A116")) / GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 3.7 )
    
    if(skillLv <= 1)
    then
        skillLv = 1
    end
    
    if(skillLv >= 18)
    then
        skillLv = 18
    end
    --DisplayTextToForce(GetPlayersAll(),skillLv)
    if(skillLv ~= GetUnitAbilityLevel(unit, GetId("T117")))
    then
        UnitRemoveAbility(unit, GetId("T117"))
        UnitAddAbility(unit,GetId("T117"))
        UnitMakeAbilityPermanent( unit, true, GetId("T117") )
        SetUnitAbilityLevel(unit, GetId("T117"),skillLv)

        UnitRemoveAbility( unit, GetId("T118"))
        UnitAddAbility(unit,GetId("T118"))
        UnitMakeAbilityPermanent( unit, true, GetId("T118") )
        SetUnitAbilityLevel(unit, GetId("T118"),skillLv)
    end
end

function A116_time_end(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A116_Timers[index]
    DestroyTimer(timer)
    A116_Timers[index] = nil
    --DisplayTextToForce(GetPlayersAll(),GetHeroStr(unit,true))
    --CreateEffByUnit("Abilities\\Spells\\Other\\Charm\\CharmTarget.mdl", unit, "origin", 1.0)
end
