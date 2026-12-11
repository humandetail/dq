local japi = require "jass.japi"

function H084_Damage(realAtker,attacker, defUnit)
    local atkUID = GetUnitTypeId(attacker)

    if 0 ~= japi.EXGetEventDamageData(2) then
        A371_Atk(attacker, defUnit, realAtker)
    end

    --灵魂守卫分身 50%/60/70....
    if atkUID == GetId('b235') or atkUID == GetId('b236') or atkUID == GetId('b237') or atkUID == GetId('b238') then
        if nil ~= A372_TempArr[GetUnitUserData(realAtker)] then
            A372_SetDamage(realAtker)
        end
    end

    if atkUID == GetId('E036') or  atkUID == GetId('b236') then
        local level = GetUnitAbilityLevel(realAtker, GetId('A373')) 
        local data = 0.9 + 0.1 * level
        japi.EXSetEventDamage(japi.GetEventDamage(0) * data)
    end
    if atkUID == GetId('E037') or  atkUID == GetId('b238') then
        local level = GetUnitAbilityLevel(realAtker, GetId('A388')) 
        local data = 0.9 + 0.1 * level
        japi.EXSetEventDamage(japi.GetEventDamage(0) * data)
    end
end

function H084_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)


    --惑幻
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A372')) )
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "detectaoe" )
            return
        end
        GroupClear(unitG)
    end

    --变身
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A373')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A388')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "metamorphosis" )
            return
        end
        GroupClear(unitG)
    end
end