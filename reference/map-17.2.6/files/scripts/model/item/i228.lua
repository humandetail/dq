function I228_Acition( )
    local tarUnit = GetSpellTargetUnit()
    local unit = GetTriggerUnit()
    local curLv = GetUnitLevel(tarUnit)
    if(30 == curLv) then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 4, "|cffffcc00该英雄等级已满..|r" )
        return
    end
    local count = 0
    for i = 1, curLv, 1 do
        if(0 == count) then
            count = 20
        elseif(curLv == i) then
            count = count * 1.4 + 20 * (i + 1) - count
        else
            count = count * 1.4 + 20 * (i + 1)
        end
    end
    AddHeroXP(tarUnit, math.floor( count ), true)
    --SetHeroLevel(tarUnit, curLv + 1, true)
    --刀圈秋季本 勤俭节约
    Mall_ActivityTask_Update_Autumn(GetOwningPlayer(unit),6, 1)
end