local function returnItem(item,worker)
    UnitAddItem( worker, CreateItem(GetId(item), GetUnitX(worker), GetUnitY(worker)) )
end

function I167_Acition( )
    local tarUnit = GetSpellTargetUnit()
    local unit = GetTriggerUnit()
    if(IsUnitIllusion(tarUnit))then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 4, "|cffffcc00你想升级的单位是幻象..|r" )
        returnItem("i127",unit)
        return
    end
    if(30 == GetUnitLevel(tarUnit)) then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 4, "|cffffcc00该英雄等级已满..|r" )
        return
    end
    AddHeroXP(tarUnit, 1400, true)
end