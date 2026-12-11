local japi = require 'jass.japi'
function H075_Damage(realAtker,attacker, defUnit)
    if GetUnitTypeId(attacker) == GetId('q102') and (2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then 
        local damage = R2I(japi.GetEventDamage(0)/4)
        japi.EXSetEventDamage(damage)
    end
end
--local H075_Num = {}
function H075_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --测试A327有没有卡住

--[[     local index = GetUnitUserData(attacker)
    if nil == H075_Num[index] then H075_Num[index] = 0 end ]]

    -----------
    --午夜凋零
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A327')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "unburrow", targetLoc ) 
--[[             H075_Num[index] = H075_Num[index] + 1
            if 5 <= H075_Num[index] then
                DisplayTimedTextToPlayer(GetOwningPlayer(attacker), 0, 0, 1, "午夜凋零卡住了814")
            end
            if nil == attacker then
                DisplayTimedTextToPlayer(GetOwningPlayer(attacker), 0, 0, 1, "nil == attacker")
            end
            if nil == targetLoc then
                DisplayTimedTextToPlayer(GetOwningPlayer(attacker), 0, 0, 1, "nil == targetLoc")
            end ]]
            return
        end
        GroupClear(unitG)
    end

    --黑洞
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A328')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
   --[[          targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "unpoisonarrows", targetLoc ) ]]
            OrderToUnit(attacker, "dismount", tarGetUnit)
            --H075_Num[index] = 0
            return
        end
        GroupClear(unitG)
    end

    --恶魔转化
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A326')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasNor(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "unrobogoblin", tarGetUnit )
            --H075_Num[index] = 0
            return
        end
        GroupClear(unitG)
    end
end