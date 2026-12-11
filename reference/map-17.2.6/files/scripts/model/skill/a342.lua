local japi = require "jass.japi"

local A342_DamageArr = {}

local function A342_GetDamage(unit,index)
    local level = GetUnitAbilityLevel(unit, GetId('A342'))
    local damage = 1000
    local intData = 3
    if 1 == level then
        damage = 1000
        intData = 2.5
    elseif 2 == level then
        damage = 1500
        intData = 5
    elseif 3 == level then
        damage = 2000
        intData = 7.5
    elseif 4 == level then
        damage = 2500
        intData = 10
    elseif 5 == level then
        damage = 3000
        intData = 12.5
    elseif 6 == level then
        damage = 4000
        intData = 15
    end
    local damage = damage +  GetHeroInt(unit, true) * intData   
    if nil ~= A341_Num[index] then
        damage = damage * (1 + A341_Num[index] * 0.2 )
    end
    if Has_A_Item(unit) then
        damage = damage * 1.4
    end
    A342_DamageArr[index] = damage
end

function A342_Damage(attacker, defUnit)
    if nil == attacker or nil == defUnit then return end
    local index = GetUnitUserData(attacker)
    local realAtker = Tower_ALL[index]
    local damage = A342_DamageArr[index]
    SetMagicDamage( realAtker, defUnit, damage )
end

local function A342_cd(unit)
    local skillCD = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, GetId('A342')), 1)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit,GetId('A342')), 1, skillCD * 0.75)
end

function A342_Action(unit, skillTarLoc, skillID)
    local index = GetUnitUserData(unit)
    local unitLoc = GetUnitLoc(unit)

    local skillID = 'T711'
    if GetUnitTypeId(unit) == GetId('G333') then
        skillID = 'T718'
    end

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), unitLoc, 0, skillID, 1, 2, 'q109' )
    SetUnitUserData(temp, index)
    local skillLoc = SomeSkillChooseLoc(unitLoc, skillTarLoc)
    IssuePointOrderLoc( temp, "carrionswarm", skillLoc)

    A342_GetDamage(unit,index)
    A341_Num[index] = 0
    Up_A341_Num(unit, index, 0)

     if Has_A_Item(unit) then
        delayTimeRunFunc(A342_cd,0.1,{unit})
    end
end