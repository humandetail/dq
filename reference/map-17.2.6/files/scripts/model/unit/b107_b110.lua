function b107_b110_Action(  )
    local tempUnit = GetSummonedUnit()
    local unit = GetSummoningUnit()
    local tempUnitID = GetUnitTypeId(tempUnit)
    local flag = 0
    if(tempUnitID == GetId('b110')) then
        flag = 1.5
    elseif(tempUnitID == GetId('b109')) then
        flag = 1.4
    elseif(tempUnitID == GetId('b108')) then
        flag = 1.3
    elseif(tempUnitID == GetId('b107')) then
        flag = 1.2
    end
    local atkNumAdd = flag * GetHeroInt(unit, true)
    SetUnitState(tempUnit, ConvertUnitState(0x12), GetUnitState(tempUnit, ConvertUnitState(0x12)) + atkNumAdd)
end