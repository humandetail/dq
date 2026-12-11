function A043_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
   -- Play_Sound_By_Unit("Units\\Orc\\HeroBladeMaster\\BladeMasterWhirlwind.wav", temp, 5)
    local effName = 'AZ_jingzi_jiansheng01_F1.MDX'
    if(GetUnitTypeId(unit) == GetId('G041')) then
        effName = 'AZ_jianrenfengbao_bai.MDX'
    end
    if(true == TxShow) then
        CreateEffAtLoc(effName, point, 5, 1)
    end

    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)

    local lv = GetUnitAbilityLevel(unit, GetId('A043'))
    local unitAtk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local damage = lv * 150 + unitAtk
    
    for i = 0, 5, 1 do
        SetRealDamagePoint( unit,i,600,loc_x,loc_y,damage)
    end
end