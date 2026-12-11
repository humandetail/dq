local japi = require 'jass.japi'
function A152_Action(unit,skillTarLoc)
    local index = IsInTable(unit, Tower_ALL)
    local point =  GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local modelScale = 2
    local skillLv = GetUnitAbilityLevel(unit, GetId('A152'))
    --创建恐怖波动伤害的马甲
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0,"T084", 1, 1, "q148")
    SetUnitScale(temp,modelScale,modelScale,modelScale )
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
    --恐怖波动特效
    local loc_x
    local loc_y
    local pointNext
    for i = 1, 3, 1 do
        loc_x = GetUnitX(unit) + i * 300 * Cos(math.rad(angle))
        loc_y = GetUnitY(unit) + i * 300 * Sin(math.rad(angle))
        pointNext = Location(loc_x,loc_y)
        --创建恐怖嚎叫的马甲
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), pointNext, 0,"T094",skillLv, 1)
        SetUnitUserData(temp, index)
        IssueImmediateOrder( temp, "howlofterror" )
        CreateEffAtLoc("Abilities\\Spells\\Other\\HowlOfTerror\\HowlCaster.mdx", pointNext, 0.5, 1.5) 
        -- DisplayTextToAll("Damage开始",10)
	end
end

function A152_Damage(unit,defUnit) 
    japi.EXSetEventDamage(0)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A152'))
    local damage = skillLv * 500 + GetHeroAgi(unit, false) * 2
    SetRealDamage(unit, defUnit, damage)
end
