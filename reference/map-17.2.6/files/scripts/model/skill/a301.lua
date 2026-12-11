local A301_Timer = {}
local A301_DefUint = {}
local A301_Local_Data = {}
local A301_unit = {}

function A301_Action(unit,skillTarLoc) 
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local tempname = "T487"
    if(GetUnitTypeId(unit) == GetId('G102')) then
        tempname = "T511"
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempname, 1, 1,"q084")
    SetUnitUserData(temp, index)
    --IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
    local point2
    local loc_x
    local loc_y
    if Has_A_Item(unit) then
        for i = 1, 9, 1 do
            loc_x = GetLocationX(point) + 100 * Cos(math.rad(i*40))
            loc_y = GetLocationY(point) + 100 * Sin(math.rad(i*40))
            point2 = Location(loc_x, loc_y)
            IssuePointOrderLoc( temp, "carrionswarm", point2 )
        end
    else
        IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
    end
end

function A301_Damage(unit, defUnit)
    local fireLv = GetUnitAbilityLevel(unit, GetId('A287'))
    local unitInt = GetHeroInt(unit, true)
    local damage = (2 + 2 * fireLv) * unitInt
    SetMagicDamage( unit, defUnit, damage )
    --眩晕
    local temp1 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(defUnit), 0, 'T512', GetUnitAbilityLevel(unit, GetId('A285')), 1 )
    IssueTargetOrder( temp1, "thunderbolt", defUnit )
    --减速
    local temp2 = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(defUnit), 0, 'T483', GetUnitAbilityLevel(unit, GetId('A286')), 1 )
    IssueTargetOrder( temp2, "slow", defUnit )
end