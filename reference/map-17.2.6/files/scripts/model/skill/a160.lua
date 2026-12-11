function A160_Action(unit,defUnit)
    -- local level = GetUnitAbilityLevel(unit, GetId('A160'))
    -- local A160_Agi = GetHeroAgi(unit, true) 
    --判断是哪个皮肤
    local eff
    if(GetUnitTypeId(unit) == GetId('G068')) then
        eff = "T664.mdx"   --魔法终结者
    else
        eff = "enchantment.mdx"   
    end
    CreateEffAtLoc(eff, GetUnitLoc(defUnit),1,1)
    local A160_Mana = GetUnitState(defUnit, UNIT_STATE_MAX_MANA) - GetUnitState(defUnit, UNIT_STATE_MANA)
    if(0 >= A160_Mana) then 
        return
    end
    local A160_Damage = A160_Mana
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    SetUnitState( defUnit, UNIT_STATE_MANA, GetUnitState(defUnit, UNIT_STATE_MAX_MANA) )
    if(Has_A_Item(unit)) then
        A160_Damage = A160_Damage * 2
    end
    SetMagicDamagePoint( unit,0,300,loc_x,loc_y,A160_Damage )
end
