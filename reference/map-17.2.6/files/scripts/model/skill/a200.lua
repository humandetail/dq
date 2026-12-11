local japi = require "jass.japi"
local A200_Number = {}

function A200_Action(unit,defUnit) 
    local Index = GetUnitUserData(unit)
    A200_Number[Index] = 1
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T225', 1, 1,"q046" )
    SetUnitUserData(temp, Index)
    IssueTargetOrder(temp, "thunderbolt", defUnit)
end

local function A200_end(Index)
    A200_Number[Index] = nil
end

function A200_Eff(unit,defUnit)
    japi.EXSetEventDamage(0)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A200'))
    local point = GetUnitLoc(defUnit)
    local Index = GetUnitUserData(unit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local HeroInt = GetHeroInt(unit, true)
    local damage
    local temp
    if(6 == skillLv)then
        damage = 6 * HeroInt + 600
    elseif(5 == skillLv)then
        damage = 5 * HeroInt + 500
    elseif(4 == skillLv)then
        damage = 4 * HeroInt + 400
    elseif(3 == skillLv)then
        damage = 3 * HeroInt + 300
    elseif(2 == skillLv)then
        damage = 2 * HeroInt + 200
    else
        damage = 1 * HeroInt + 100
    end
    if(Has_A_Item(unit)) then
        damage = damage * 2
    end
    if(Has_A_Item(unit)) then
        SetMagicDamagePoint(unit, 0, 300, loc_x, loc_y, damage)
    else
        SetMagicDamage(unit, defUnit, damage)
    end

    temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T226', 1, 2)
    SetUnitUserData(temp, Index)
    IssueTargetOrder(temp, "slow", defUnit)

    A200_Number[Index] = A200_Number[Index] + 1
    --DisplayTextToForce(GetPlayersAll(), A200_Number[Index])
    if (A200_Number[Index] > 10) then
        A200_end(Index)
        return
    end

    local unitTarg
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
    for _ in _loop_() do
        unitTarg = FirstOfGroup(unitG)
        if (nil == unitTarg) then
            A200_end(Index)
            break 
        end
        GroupRemoveUnit(unitG, unitTarg)
        if(defUnit ~= unitTarg and IsUnitOwnedByPlayer(unitTarg, Player(11)) and GetUnitState(unitTarg, UNIT_STATE_LIFE) > 0) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T225', 1, 1,"q046" )
            SetUnitUserData(temp, Index)  
            IssueTargetOrder(temp, "thunderbolt", unitTarg)
            break
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end