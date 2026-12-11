function A172_Action(unit,skillTarLoc)
    local Index = IsInTable(unit, Tower_ALL)
    local point =  GetUnitLoc(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A172'))
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local loc_x
    local loc_y
    local pointNext
    local temp
    for i = 1, 5, 1 do
        loc_x = GetUnitX(unit) + i * 300 * Cos(math.rad(angle))
        loc_y = GetUnitY(unit) + i * 300 * Sin(math.rad(angle))
        pointNext = Location(loc_x,loc_y)
        --创建烈火焚身的马甲
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), pointNext, 0,"T182",skillLv, 4)
        SetUnitUserData(temp, Index)
        IssuePointOrderLoc( temp, "blizzard", pointNext)
        if(GetUnitTypeId(unit) == GetId('G095')) then
            CreateEffAtLoc("Hero_TwinHeadDragon_N1S_R_Fire.mdx", pointNext, 3, 1.2) 
        else
            CreateEffAtLoc("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeTarget.mdl", pointNext, 0.1, 1) 
            CreateEffAtLoc("Abilities\\Spells\\Human\\FlameStrike\\FlameStrike2.mdl", pointNext, 3, 1) 
            CreateEffAtLoc("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeEmbers.mdl", pointNext, 3, 5) 
            CreateEffAtLoc("Abilities\\Spells\\Human\\FlameStrike\\FlameStrikeDamageTarget.mdl", pointNext, 3, 5) 
        end
    end
end
