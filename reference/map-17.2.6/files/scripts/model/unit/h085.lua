function H085_Damage(realAtker,attacker, defUnit)

end

function H085_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)

    --死亡旋风
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A374')))
    then
        IssueImmediateOrder( attacker, "fanofknives" )
        return
    end
    --超载运行
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A375')))
    then
        IssueImmediateOrder( attacker, "coupletarget" )
        return
    end

    --锯齿飞轮
    if Unit_Ability_Has_Cool_Down(attacker, GetId('A376')) 
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "detectaoe", targetLoc )
            return
        end
        GroupClear(unitG)
    end 


end