local japi = require "jass.japi"
--腐蚀皮肤
function A399_Damage(realAtker,defUnit)
    local level = GetUnitAbilityLevel(realAtker, GetId('A399'))
    if 0 >= level then return end
    
    japi.EXSetEventDamage(japi.GetEventDamage(0) * (level * 0.1 + 1.4))

    if 0 ~= japi.EXGetEventDamageData(2) then
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(realAtker), GetUnitLoc(realAtker), 0, "T723", level, 0.5)
        SetUnitUserData(temp, GetUnitUserData(unit))
        IssueTargetOrder(temp, "slow", defUnit)
    end
end

--毒性攻击
function A400_Damage(realAtker,defUnit)
    local level = GetUnitAbilityLevel(realAtker, GetId('A400'))
    if 0 >= level then return end
    
    if 0 ~= japi.EXGetEventDamageData(2) then
        SetPhyDamage(realAtker, defUnit, GetHeroAgi(realAtker, false) * level * 0.5)
    end
end

function A400_LvUp(unit)
    SetHeroAgi(unit, GetHeroAgi(unit, false) + 50, false)
end

--蝮蛇突袭
function A401_Add_A(unit)
    if 0 >= GetUnitAbilityLevel(unit, GetId('A401')) then
        UnitAddAbility(unit, GetId('A401'))
        UnitMakeAbilityPermanent(unit, true, GetId("A401"))
        SetUnitState(unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 300 )
        SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 300)
    end
end

function A401_Remove_A(unit)
    if 0 < GetUnitAbilityLevel(unit, GetId('A401')) then
        UnitRemoveAbility(unit, GetId('A401'))
        SetUnitState(unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) - 300 )
        SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) - 300)
    end
end