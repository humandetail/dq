local japi = require "jass.japi"
function n199_Damage(realAtker,attacker,defUnit)
    --力量压制
    if(0 < GetUnitAbilityLevel(attacker, GetId('N086')) and 0 ~= japi.EXGetEventDamageData(2) and N086_Get_probability())
    then
        N086_Action()
    end
end

function n199_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --群体投石(岩石傀儡)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N082')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N083')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N084')) or
    Unit_Ability_Has_Cool_Down(attacker, GetId('N085'))) 
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToLoc( attacker, "spellshieldaoe", GetUnitLoc(tarGetUnit) )
            return
        end
        GroupClear(unitG)
    end
    --投石(岩石傀儡)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N079')) or  
    Unit_Ability_Has_Cool_Down(attacker, GetId('N080')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N081'))) 
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "creepthunderbolt", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --减速(岩石傀儡)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N076')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N077')) or 
    Unit_Ability_Has_Cool_Down(attacker, GetId('N078'))) 
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "slow", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --雷霆一击（肉山）
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('N087')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "creepthunderclap" )
            return
        end
        GroupClear(unitG)
    end
end