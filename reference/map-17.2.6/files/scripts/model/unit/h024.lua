function H024_Damage(realAtker,attacker, defUnit)
    --棒击大地
    if(GetUnitTypeId(attacker) == GetId('q017'))
    then
        A076_Damage(realAtker,defUnit)
        --如意棒法且不在触发阶段
        if(GetUnitAbilityLevel(realAtker, GetId('A077')) > 0 and GetUnitAbilityLevel(realAtker, GetId('A078')) == 0)
        then
            A077_Action(realAtker)
        end
    end

    --猴子猴孙
    if((GetUnitTypeId(attacker) == GetId('b117') or GetUnitTypeId(attacker) == GetId('b118')
     or GetUnitTypeId(attacker) == GetId('b139') or GetUnitTypeId(attacker) == GetId('b140')
     or GetUnitTypeId(attacker) == GetId('b241') or GetUnitTypeId(attacker) == GetId('b242'))
     and GetUnitAbilityLevel(realAtker, GetId('A077')) > 0 and GetUnitAbilityLevel(realAtker, GetId('A078')) <= 0)
    then
        A077_Action(realAtker)
    end
end

function H024_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --棒击大地
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A076')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "revive", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --猴子猴孙
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A079')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "repair", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end