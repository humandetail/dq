local japi = require 'jass.japi'
function H072_Damage(realAtker,attacker, defUnit)

end

function H072_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --洗礼
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A317')))
    then
        tarGetUnit = A317_Tar_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "uncorporealform" ,tarGetUnit)
        return
    end
    --天国恩赐
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A318')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A330')))
    then
        tarGetUnit = A318_Tar_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "frostarmor" ,tarGetUnit)
        return
    end
    --守护天使
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A319')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A331')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "battleroar" )
            return
        end
        GroupClear(unitG)
    end
end