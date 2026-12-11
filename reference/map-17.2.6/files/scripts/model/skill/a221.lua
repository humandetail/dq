function A221_Action(unit)
    local unit = GetTriggerUnit()
    local skillLv = GetUnitAbilityLevel(unit, GetId('A221'))
    local damage
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    if(1 == skillLv) then
        damage = (GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.2) + (atk*0.5)
    elseif (2 == skillLv) then
        damage = (GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.4) + (atk*1.0)
    elseif (3 == skillLv) then
        damage = (GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.6) + (atk*1.5)
    elseif (4 == skillLv) then
        damage = (GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.8) + (atk*2.0)
    elseif (5 == skillLv) then
        damage = (GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 1.0) + (atk*2.5)
    elseif (6 == skillLv) then
        damage = (GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 1.2) + (atk*3.0) 
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    SetPhyDamagePoint( unit,0,600,loc_x,loc_y,damage )
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G099')) then
            CreateEffByUnit("Hero_TideHunter_N2S_C_source.MDX",unit, "origin",0.1,2)
        end
    end
end