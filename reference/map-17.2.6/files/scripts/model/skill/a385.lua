local A385_Arr = {}

function A385_Action(unit, skillTarLoc)
    local index = GetUnitUserData(unit)
    if nil ==  A385_Arr[index] then
        A385_Arr[index] = 0
    end
    if 1 <= A385_Arr[index] then return end
    local level = GetUnitAbilityLevel(unit, GetId('A385'))
    A385_Arr[index] = level
    local SkillName = "T36"..level
    if GetUnitTypeId(unit) == GetId("G334") then
        SkillName = "T37"..level
    end

    SetUnitVertexColor(unit, PercentTo255(255), PercentTo255(255), PercentTo255(255), PercentTo255(40))
    CreateEffByUnit("A385_2.MDX",unit, "overhead",1,1)
    UnitAddAbility(unit, GetId(SkillName))
    UnitMakeAbilityPermanent( unit, true, GetId(SkillName) )
end


function A385_Attack(Hero, defUnit)
    local index = GetUnitUserData(Hero)
    if nil == A385_Arr[index] or 1 > A385_Arr[index] then
       return
    end
    local level = GetUnitAbilityLevel(Hero, GetId('A385'))
    local damage = GetHeroAgi(Hero, true) * level * 2
    local def = level * 10
    SetRealDamage(Hero, defUnit, damage)
    SetUnitVertexColor(Hero, PercentTo255(255), PercentTo255(255), PercentTo255(255), PercentTo255(255))
    CreateEffByUnit("A385_2.MDX",Hero, "overhead",1,1)
    
    local SkillName = "T36"..A385_Arr[index]
    UnitRemoveAbility(Hero, GetId(SkillName))
    SkillName = "T37"..A385_Arr[index]
    UnitRemoveAbility(Hero, GetId(SkillName))
    
    A385_Arr[index] = 0
end