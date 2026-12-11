function A314_Action(unit,defUnit)
    if(nil == unit or nil == defUnit) then
        return
    end
    local index = GetUnitUserData(unit)
    local point = PolarProjectionBJ(GetUnitLoc(defUnit), 150, GetRandomInt(1, 360))
    --方向是面向怪物的
    local angle = AngleBetweenPoints(point,GetUnitLoc(defUnit))
    local tempname = "q096"
    if(GetUnitTypeId(unit) == GetId('G110')) then
        tempname = "q106"
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetLocationX(point), GetLocationY(point), angle)
    --给个自定义值
    SetUnitUserData(temp, index)
    --调下透明度
    SetUnitVertexColor(temp, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    --赋予攻击力
   -- SetUnitState( temp, ConvertUnitState(0x12), 1)
    --给个技能
    UnitAddAbility( temp, GetId("A314") )
    SetUnitAbilityLevel(temp, GetId("A314"), GetUnitAbilityLevel(unit, GetId('A314')))
    UnitMakeAbilityPermanent( temp, true, GetId("A314") )
    UnitAddAbility( temp, GetId("A315") )
    SetUnitAbilityLevel(temp, GetId("A315"), GetUnitAbilityLevel(unit, GetId('A315')))
    UnitMakeAbilityPermanent( temp, true, GetId("A315") )
    --令他攻击
    IssueTargetOrder( temp, "attack", defUnit )
    UnitApplyTimedLife(temp, GetId("BHwe"), 1)
end

function A314_damage(unit,temp,defUnit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A314'))
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local damage = atk * (skillLv  + 1) + 200 + 200 * skillLv
    if(0 < GetUnitAbilityLevel(defUnit, GetId('J104')))then
        damage = damage * 2
    end
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    Item_Attack_Action(unit, defUnit)
    SetRealDamagePoint( unit,0,260,loc_x,loc_y,damage)
    CreateEffAtLoc("T570.mdx", GetUnitLoc(defUnit), 0.1, 1) 
    UnitApplyTimedLife(temp, GetId("BHwe"), 0.1)
    SetUnitVertexColor(temp, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(0))
end

function A314_Get_probability(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A314'))
    if(1 == level)
    then
        return 14
    elseif(2 == level)
    then
        return 16
    elseif(3 == level)
    then
        return 18
    elseif(4 == level)
    then
        return 20
    elseif(5 == level)
    then
        return 22
    elseif(6 == level)
    then
        return 24
    else
        return 0
    end
end