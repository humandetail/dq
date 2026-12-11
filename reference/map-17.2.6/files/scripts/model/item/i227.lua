function I227_Acition( )
    local tarUnit = GetSpellTargetUnit()
    local unit = GetTriggerUnit()
    if(30 == GetUnitLevel(tarUnit)) then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 4, "|cffffcc00该英雄等级已满..|r" )
        return
    end
    AddHeroXP(tarUnit, 20000, true)
    --刀圈秋季本 勤俭节约
    Mall_ActivityTask_Update_Autumn(GetOwningPlayer(unit),6, 1)
end