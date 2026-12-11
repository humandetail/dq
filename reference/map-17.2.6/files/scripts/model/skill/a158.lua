function A158_Action(realAtker,defUnit,attacker)
    local index = IsInTable(realAtker, Tower_ALL)
    local A158_level = GetUnitAbilityLevel(realAtker, GetId('A158'))
    local Demage_Mana = A158_level * 30 + 40
    if(Has_A_Item(realAtker)) then
        Demage_Mana = Demage_Mana + GetUnitState(defUnit, UNIT_STATE_MAX_MANA) * 0.01
    end
    
    if ( Demage_Mana > GetUnitState(defUnit, UNIT_STATE_MANA)) then
        Demage_Mana = GetUnitState(defUnit, UNIT_STATE_MANA)
    end
    SetUnitState( defUnit, UNIT_STATE_MANA, GetUnitState(defUnit, UNIT_STATE_MANA) - Demage_Mana )
    
    --判断是哪个皮肤
    local eff
    if(GetUnitTypeId(realAtker) == GetId('G068')) then
        eff = "AZ_D036.MDX"   --魔法终结者
    else
        eff = "Abilities\\Spells\\Human\\Feedback\\SpellBreakerAttack.mdl"   
    end
    
    CreateEffByUnit(eff, defUnit, "origin", 0.5)

--[[     if(2 ~= Game_Mode and false == IsShopBoss(defUnit) and GetUnitTypeId(defUnit) ~= GetId('mBOS')) then
        local rate = 0.25
        if(realAtker == attacker) then
            rate = 0.5
        end
        SetMagicDamage( realAtker, defUnit, Demage_Mana * rate )
    end ]]
    -- DisplayTextToForce(GetPlayersAll(), "Demage_Mana:  " .. Demage_Mana)
end
