

function A390_Action(unit)
    -- SetUnitAnimation(temp, "Spell Slam")
    local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A390'))
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    if 0 >= level then return end

    local dameage = 500
    if 1 == level then
        dameage = 500 + GetHeroStr(unit, true) * 3
    elseif 2 == level then
        dameage = 1000 + GetHeroStr(unit, true) * 5
    elseif 3 == level then
        dameage = 1500 + GetHeroStr(unit, true) * 7
    elseif 4 == level then
        dameage = 2000 + GetHeroStr(unit, true) * 9
    elseif 5 == level then
        dameage = 2500 + GetHeroStr(unit, true) * 11
    elseif 6 == level then
        dameage = 3000 + GetHeroStr(unit, true) * 13
    end

    -- SetPhyDamagePoint(unit, delaytime, 400, loc_x, loc_y, dameage)
    
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    local defUnit
    local temp 
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then 
            delayTimeRunFunc(SetPhyDamage, 0.5, {unit, defUnit, dameage})
            -- SetPhyDamage(unit, defUnit, dameage)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 

    delayTimeRunFunc(function (unit)
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T593', 1.5, 1 )
        SetUnitUserData(temp, GetUnitUserData(unit))
        IssueImmediateOrder( temp, "stomp" )
    end, 0.5, {unit})
    
    if TxShow then
        CreateEffAtLoc("explosion.mdx", GetUnitLoc(unit), 0.5, 1.5)
    end

    local temp = A393_TempArr[index]
    if (GetUnitTypeId(unit) == GetId('H089') or GetUnitTypeId(unit) == GetId('G336')) and temp then
        A390_Action(temp)
        SetUnitAnimation(temp, "Spell,Slam")
        -- IssueImmediateOrder(temp, "clusterrockets")

        -- delayTimeRunFunc(A393_Remove, 2, {unit})
    end
end