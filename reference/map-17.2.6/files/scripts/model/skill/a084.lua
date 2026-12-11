function A084_Action(unit)
    if(3 < GetRandomInt(0, 10))then
        return
    end
    local damageFlag = 0
    if(0 < GetUnitAbilityLevel(unit, GetId('B088'))) then
        damageFlag = 0.3
    elseif(0 < GetUnitAbilityLevel(unit, GetId('B087'))) then
        damageFlag = 0.25
    elseif(0 < GetUnitAbilityLevel(unit, GetId('B086'))) then
        damageFlag = 0.2
    elseif(0 < GetUnitAbilityLevel(unit, GetId('B085'))) then
        damageFlag = 0.15
    elseif(0 < GetUnitAbilityLevel(unit, GetId('B084'))) then
        damageFlag = 0.1
    elseif(0 < GetUnitAbilityLevel(unit, GetId('B083'))) then
        damageFlag = 0.05
    end
    --DisplayTextToForce(GetPlayersAll(), "技能等级"..damageFlag)
    --Abilities\Spells\Undead\ReplenishMana\ReplenishManaCasterOverhead.mdl
    if true == TxShow and GetUnitTypeId(unit) == GetId('G326') then
        CreateEffByUnit("Hero_ObsidianDestroyer_N1S_E_Source.mdl", unit, "overhead",1)
    elseif true == TxShow then
        CreateEffByUnit("Abilities\\Spells\\Undead\\ReplenishMana\\ReplenishManaCasterOverhead.mdl", unit, "overhead",1)
    end
   -- CreateEffByUnit("Abilities\\Spells\\Undead\\ReplenishMana\\SpiritTouchTarget.mdl", unit, "overhead",2)
    SetUnitState(unit,UNIT_STATE_MANA , GetUnitState( unit,UNIT_STATE_MAX_MANA )*damageFlag + GetUnitState( unit,UNIT_STATE_MANA))
end

function A084_Study(skillUnit)
    local level = GetUnitAbilityLevel(skillUnit, GetId('A244'))
    if 1 == level then
        SetUnitState(skillUnit,UNIT_STATE_MAX_MANA , GetUnitState( skillUnit,UNIT_STATE_MAX_MANA ) + 2000)
        SetUnitState(skillUnit,UNIT_STATE_MANA , GetUnitState( skillUnit,UNIT_STATE_MANA ) + 2000)
    end
    SetUnitState(skillUnit,UNIT_STATE_MAX_MANA , GetUnitState( skillUnit,UNIT_STATE_MAX_MANA ) + 1000)
    SetUnitState(skillUnit,UNIT_STATE_MANA , GetUnitState( skillUnit,UNIT_STATE_MANA ) + 1000)
end

