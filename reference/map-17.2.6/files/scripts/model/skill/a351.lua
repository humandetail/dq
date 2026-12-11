local A352_Arr = {}
local A351_Skillid = {GetId("A352"), GetId("A353")}

function A351_Study(skillUnit, skillType) 
    if 0 < GetUnitAbilityLevel(skillUnit, GetId('A353'))  then
        SetUnitAbilityLevel(skillUnit, GetId('A353'), GetUnitAbilityLevel(skillUnit, GetId('A351')))
        return
    end
    if 0 < GetUnitAbilityLevel(skillUnit, GetId('A352'))  then
        SetUnitAbilityLevel(skillUnit, GetId('A352'), GetUnitAbilityLevel(skillUnit, GetId('A351')))
        return
    end



    local index = GetUnitUserData(skillUnit)
    if nil == A352_Arr[index] then
        A352_Arr[index] = 0
    end
    A352_Arr[index] = A352_Arr[index] + 1
    if 1 < A352_Arr[index] then
        return
    end
    UnitAddAbility(skillUnit, GetId("A353"))
    UnitMakeAbilityPermanent( skillUnit, true, GetId("A353") )
end

function A351_Action(unit, skillID)
    for i,v in pairs(A351_Skillid)do
        UnitRemoveAbility( unit, v)
    end
    --unit传进来还没变?所以要反着写？
    if GetUnitTypeId(unit) == GetId('H080') then
        UnitAddAbility(unit, GetId("A352"))
        UnitMakeAbilityPermanent( unit, true, GetId("A352") )
        SetUnitAbilityLevel(unit, GetId('A352'), GetUnitAbilityLevel(unit, GetId('A351')))
     else
        UnitAddAbility(unit, GetId("A353"))
        UnitMakeAbilityPermanent( unit, true, GetId("A353") )
        SetUnitAbilityLevel(unit, GetId('A353'), GetUnitAbilityLevel(unit, GetId('A351')))
     end

end



function A353_Atk(attacker,defUnit)
    if 25 < GetRandomInt(1, 100) then
        return
    end
    local damage = 0
    if 1 == GetUnitAbilityLevel(attacker, GetId('A353'))  then
        damage = 1000
    elseif 2 == GetUnitAbilityLevel(attacker, GetId('A353'))  then
        damage = 1300
    elseif 3 == GetUnitAbilityLevel(attacker, GetId('A353'))  then
        damage = 1600
    elseif 4 == GetUnitAbilityLevel(attacker, GetId('A353'))  then
        damage = 2000
    elseif 5 == GetUnitAbilityLevel(attacker, GetId('A353'))  then
        damage = 2500
    elseif 6 == GetUnitAbilityLevel(attacker, GetId('A353'))  then
        damage = 3000

    end
    SetRealDamagePoint( attacker,0,800,GetUnitX(defUnit),GetUnitY(defUnit), damage )
    CreateEffAtLoc("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", GetUnitLoc(defUnit), 0.8, 1.6)

end

function A352_Atk(attacker,defUnit)
    if 15 < GetRandomInt(1, 100) then
        return
    end
    local damage = GetUnitState(attacker, ConvertUnitState(0x13)) + GetUnitState(attacker, ConvertUnitState(0x12))
    if 1 == GetUnitAbilityLevel(attacker, GetId('A352'))  then
        damage = damage * 2
    elseif 2 == GetUnitAbilityLevel(attacker, GetId('A352'))  then
        damage = damage * 2.5
    elseif 3 == GetUnitAbilityLevel(attacker, GetId('A352'))  then
        damage = damage * 3
    elseif 4 == GetUnitAbilityLevel(attacker, GetId('A352'))  then
        damage = damage * 3.5
    elseif 5 == GetUnitAbilityLevel(attacker, GetId('A352'))  then
        damage = damage * 4
    elseif 6 == GetUnitAbilityLevel(attacker, GetId('A352'))  then
        damage = damage * 4.5
    end
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T081', 1, 1 )
    SetUnitUserData(temp, IsInTable(attacker, Tower_ALL)) 
    IssueTargetOrder( temp, "thunderbolt", defUnit )
    CreateTextTagByUnit("重击"..damage, 0.025, defUnit)
    SetPhyDamage( attacker, defUnit, damage )
end