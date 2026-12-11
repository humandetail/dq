local japi = require "jass.japi"
function H056_Damage(realAtker,attacker, defUnit)
    --兽王--战鹰闪电攻击
    if(0 ~= japi.EXGetEventDamageData(2) and (GetUnitTypeId(attacker) == GetId('b162') or GetUnitTypeId(attacker) == GetId('b163') or GetUnitTypeId(attacker) == GetId('b164') or GetUnitTypeId(attacker) == GetId('b165') or GetUnitTypeId(attacker) == GetId('b166') or GetUnitTypeId(attacker) == GetId('b167')))then
        A216_lightattack(attacker, defUnit)
    end
    --兽王--战鹰皮肤闪电攻击
    if(0 ~= japi.EXGetEventDamageData(2) and (GetUnitTypeId(attacker) == GetId('b174') or GetUnitTypeId(attacker) == GetId('b175') or GetUnitTypeId(attacker) == GetId('b176') or GetUnitTypeId(attacker) == GetId('b177') or GetUnitTypeId(attacker) == GetId('b178') or GetUnitTypeId(attacker) == GetId('b179')))then
        A216_lightattack(attacker, defUnit)
    end
end

function H056_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --野性飞斧
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A214')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "carrionswarm", targetLoc )
            return
        end
        GroupClear(unitG)
    end      
    --动物伙伴
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A215')))
    then
        IssueImmediateOrderById( attacker,852261)
        return
    end
    --动物伙伴皮肤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A250')))
    then
        IssueImmediateOrderById( attacker,852261)
        return
    end
end