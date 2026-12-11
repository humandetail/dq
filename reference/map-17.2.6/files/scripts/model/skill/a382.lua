local A382_timer = {}


local function A382_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A382_timer)
    local unit = Tower_ALL[index]
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    SetPhyDamagePoint( unit, 0.5, 10000, loc_x, loc_y, 1 )
    DestroyTimer(timer)
    A382_timer[index] = nil
end


function A382_Action(unit)
    local index = GetUnitUserData(unit)
    local skillLv =  GetUnitAbilityLevel(unit, GetId('A382'))
    local loc = GetUnitLoc(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local mon
    if(true == TxShow) then
        CreateEffAtLoc("Flamestrike Nature II.mdl", loc, 2 , 1 )
    end
    local timer = A382_timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    local temp = CreateTempAndSetAbilityLv( GetOwningPlayer(unit), loc, 0, "T351", skillLv, 1 )
    -- SetUnitUserData(temp, index)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
    for _ in _loop_() do
        --使用单元组的第一个
        mon = FirstOfGroup(unitG)
        --不满足条件就没了
        if (nil == mon) then break end
        --已经用完的移出单元组
         GroupRemoveUnit(unitG, mon)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "entanglingroots", mon )
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  

    timer = CreateTimer()
    TimerStart(timer, 5, false, A382_Over)
    A382_timer[index] = timer

    --自然之力长树
    A380_Action(unit,unit)

end