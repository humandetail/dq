local japi = require "jass.japi"
function H041_Damage(realAtker,attacker, defUnit)
    --强力击
    if(GetUnitTypeId(attacker) == GetId('q033'))
    then
        A162_Damage(realAtker,defUnit)
    end

    --集中火力减少攻击
    if(0 ~= japi.EXGetEventDamageData(2) and 0 < GetUnitAbilityLevel(attacker, GetId('B060')) and false == Has_A_Item(attacker))
    then
        damage = japi.GetEventDamage(0)
        damage = A163_Debuff_Dur(attacker,damage)
        japi.EXSetEventDamage(damage)
    end
end

function H041_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --束缚击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A161')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 850, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "thunderbolt", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --集中火力
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A163')))
    then
        IssueImmediateOrder( attacker, "evileye" )
        return
    end
    --强力击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A162')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end