function A069_Study(unit, skillType)
    local lv = GetUnitAbilityLevel(unit, skillType)
    local scale = 0.5+0.2*lv
    if(GetUnitTypeId(unit) == GetId('G059')) then
        scale = scale * 1.6
    end
    SetUnitScale(unit,scale,scale,scale )
    if 1 == lv then
        SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + 90)
    else
        SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + 110)
    end
    CreateEffByUnit("Abilities\\Spells\\NightElf\\Taunt\\TauntCaster.mdl", unit, "chest", 1.5)
end



