local japi = require "jass.japi"
function H058_Damage(realAtker,attacker, defUnit)
    if nil == realAtker then
        return
    end
    --变体攻击 
    if(GetUnitTypeId(attacker) == GetId('q056'))
    then
        A224_Damage(realAtker, defUnit)
    end

    --波浪形态
    if(GetUnitTypeId(attacker) == GetId('q057'))
    then
        A223_Damage(realAtker, defUnit)
    end
end

function H058_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --变体攻击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A224')))
    then
        OrderToUnit(attacker, "creepheal", defUnit)
        return
    end
    --波浪形态
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A223')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "absorb", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end