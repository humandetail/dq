local japi = require "jass.japi"
function H021_Damage(realAtker,attacker, defUnit)
    --战棍
    if(GetUnitAbilityLevel(attacker, GetId('B048')) > 0 and 0 ~= japi.EXGetEventDamageData(2))
    then
        A068_Action1(attacker, defUnit , japi.GetEventDamage(0))
    end

    if GetUnitTypeId(attacker) == GetId('q149') then
        A067_Damage(realAtker, defUnit)
    end
end

function H021_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --战棍
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A068')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A149')))
    then
        IssueImmediateOrder( attacker, "berserk" )
        return
    end
    --山崩
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A067')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A148')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 550, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "blizzard", targetLoc )
            return
        end
        GroupClear(unitG)
    end
end