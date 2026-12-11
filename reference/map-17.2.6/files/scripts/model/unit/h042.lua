local japi = require "jass.japi"
function H042_Damage(realAtker,attacker, defUnit)
    if nil == realAtker then
        return
    end

    if 0 ~= japi.EXGetEventDamageData(2) then
        --强化图腾
        if GetUnitAbilityLevel(attacker, GetId('B177')) > 0
        then
            A164_T322_Action(attacker)
        end

        --力量压制 - 偷取
        if(0 < GetUnitAbilityLevel(attacker, GetId('T325')) and A164_T325_Get_probability())
        then
            A164_T325_Action()
        end
    end

    --吸魂巫术 - 偷取
    if GetUnitTypeId(attacker) == GetId('q047')
    then
        A164_T323_Action(realAtker)
    end

    --秘术异蛇  
    if(GetUnitTypeId(attacker) == GetId('q034') and 0 < GetUnitAbilityLevel(realAtker, GetId('T302')))
    then

        A164_T302_Eff(realAtker,defUnit)
    end

    --混乱之箭
    if(GetUnitTypeId(attacker) == GetId('q035') and 0 < GetUnitAbilityLevel(realAtker, GetId('T303')))
    then

        A164_T303_Damage(realAtker,attacker,defUnit)
    end
end

function H042_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --吞噬有技能CD且消化了
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A164')) and nil == A164_Timers[IsInTable(attacker, Tower_ALL)])
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1100, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "channel", tarGetUnit)
            return
        else
            GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1100, null)
            tarGetUnit = hasMon(unitG)
            if (nil ~= tarGetUnit) then
                OrderToUnit( attacker, "channel", tarGetUnit )
                return
            end
        end
        GroupClear(unitG)
    end
    --焦土
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A165')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
    --末日
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A166')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasHero(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "doom", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end

    --查克拉魔法 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T300')))
    then
        tarGetUnit = A164_T300_Auto_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "acolyteharvest" ,tarGetUnit)
        return
    end
    --秘术异蛇 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T302')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "chainlightning", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
    --混乱之箭 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T303')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit(attacker, "acolyteharvest", tarGetUnit)
            return
        end
        GroupClear(unitG)
    end
    --战争践踏 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T310')))
    then
        IssueImmediateOrder( attacker, "thunderclap" )
        return
    end
    --招狼
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T326')))
    then
        IssueImmediateOrder( attacker, "spiritwolf" )
        return
    end
    --死亡旋风 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T327')))
    then
        IssueImmediateOrder( attacker, "acolyteharvest" )
        return
    end
    --巨浪
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T328')))
    then
        OrderToUnit(attacker, "thunderbolt", defUnit)
        return
    end
    --嗜血渴望 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T311')))
    then
        IssueImmediateOrder( attacker, "acolyteharvest" )
        return
    end
    --编织 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T313')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "resurrection", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --阎刃 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T314')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 650, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "acolyteharvest", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --压倒性优势 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T315')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "blizzard", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --狂战士的怒吼 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T301')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 550, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            IssueImmediateOrder( attacker, "stomp" )
            return
        end
        GroupClear(unitG)
    end
    --邪恶祭祀 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T317')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasNor(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "acolyteharvest", tarGetUnit )
            return
        end
        GroupClear(unitG)
    end
    --冰霜魔盾 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T318')))
    then
        tarGetUnit = A164_T318_Tar_DefUnit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "acolyteharvest" ,tarGetUnit)
        return
    end
    --强化图腾 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T322')))
    then
        IssueImmediateOrder( attacker, "roar" )
        return
    end
    --吸魂巫术 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T323')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "cripple", targetLoc )
            return
        end
        GroupClear(unitG)
    end
    --鱼人碎击 - 偷取
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('T324')))
    then
        IssueImmediateOrder( attacker, "acolyteharvest" )
        return
    end
end