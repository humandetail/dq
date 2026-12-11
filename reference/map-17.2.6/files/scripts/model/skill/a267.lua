function A267_Damage(unit, defUnit)
    UnitRemoveAbility(defUnit, GetId('B186'))
    local distance = DistanceBetweenPoints(GetUnitLoc(unit),GetUnitLoc(defUnit))
    local mana = GetUnitState(unit, UNIT_STATE_MANA)
    local level
    if(GetUnitTypeId(unit) == GetId('G093')) then
        level = GetUnitAbilityLevel(unit, GetId('A274'))
    else
        level = GetUnitAbilityLevel(unit, GetId('A267'))
    end
   -- DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..level)
    if distance > 2000 then
        distance = 2000
    end
    local numberDis = 10000
    if level >= 6 then
        numberDis = 1000
    elseif level == 5 then
        numberDis = 1200
    elseif level == 4 then
        numberDis = 1600
    elseif level == 3 then
        numberDis = 2000
    elseif level == 2 then
        numberDis = 2400
    else
        numberDis = 2800
    end
    --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..numberDis)
    local damage =  R2I(mana * distance/numberDis)
    SetMagicDamage( unit, defUnit, damage )
    --打的怪头上飘个伤害数字
    local damageStr = tostring(damage)
    if("0" == damageStr) then
        return
    end
    local len = #damageStr
    local scaleNum = 0.03
    local lifeTime = 0.6
    if(5 < len) then
        scaleNum = 0.05
        lifeTime = 1.0
    elseif(4 < len) then
        scaleNum = 0.045
        lifeTime = 0.9
    elseif(3 < len) then
        scaleNum = 0.04
        lifeTime = 0.8
    elseif(2 < len) then
        scaleNum = 0.035
        lifeTime = 0.7
    end
    local text = CreateTextTag()
    SetTextTagPermanent( text, false )
    SetTextTagText(text, damageStr, scaleNum)
    SetTextTagPosUnit(text, defUnit, -50)
    local x_sped = (3 + GetRandomInt(1, 60)) / 1000 --0.005~0.025
    local y_sped = (20 + GetRandomInt(1, 35)) / 1000 --0.025~0.07
    SetTextTagVelocity( text, x_sped, y_sped )
    SetTextTagLifespan( text, lifeTime )
    SetTextTagColor(text, PercentTo255(65), PercentTo255(105), PercentTo255(225), PercentTo255(100))
end