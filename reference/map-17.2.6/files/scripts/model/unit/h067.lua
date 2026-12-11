local japi = require "jass.japi"
function H067_Damage(realAtker,attacker, defUnit)
    if nil == realAtker then
        return
    end
    if(isPhyDamage(japi.EXGetEventDamageData(4))) then
        --冰封魔印
        local index = GetUnitUserData(realAtker)
        if nil ~= A269_Timers[index] then
            local A269_level
            if(GetUnitTypeId(realAtker) == GetId('G094')) then
                A269_level = GetUnitAbilityLevel(realAtker, GetId('A276'))
            else
                A269_level = GetUnitAbilityLevel(realAtker, GetId('A269'))
            end
            japi.EXSetEventDamage(japi.GetEventDamage(0) * (A269_level * 0.05 + 1))
        end
    end
    if 0 ~= japi.EXGetEventDamageData(2) then
        --海象神拳
        if GetUnitAbilityLevel(attacker, GetId('T433')) > 0
        then
            A270_Attack(realAtker,defUnit,japi.GetEventDamage(0))
        end
        --海象神拳A杖
        if(GetUnitAbilityLevel(attacker, GetId('A270')) > 0)
        then
            A270_damage(attacker)
        end
    end
end

function H067_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --寒冰片
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A268')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "charm", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --冰封魔印
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A269')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A276'))) then
        IssueImmediateOrder( attacker, "summongrizzly" )
        return
    end
    --海象神拳
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A270'))) then
        IssueImmediateOrder( attacker, "roar" )
        return
    end
end