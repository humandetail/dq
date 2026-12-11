function i240_254_Action(unit, temp)
    --红
    if(nil ~= HasItem(unit, GetId('i250')) or nil ~= HasItem(unit, GetId('i337'))) then
        UnitAddAbility( temp, GetId('T085') )
        SetUnitAbilityLevel(temp, GetId('T085'), 3)
    elseif(nil ~= HasItem(unit, GetId('i249'))) then
        UnitAddAbility( temp, GetId('T085') )
        SetUnitAbilityLevel(temp, GetId('T085'), 2)
    elseif(nil ~= HasItem(unit, GetId('i243'))) then
        UnitAddAbility( temp, GetId('T085') )
        SetUnitAbilityLevel(temp, GetId('T085'), 1)
    end
    --绿
    if(nil ~= HasItem(unit, GetId('i252')) or nil ~= HasItem(unit, GetId('i337'))) then
        UnitAddAbility( temp, GetId('T086') )
        SetUnitAbilityLevel(temp, GetId('T086'), 3)
        if(IsUnitType(temp, UNIT_TYPE_MELEE_ATTACKER)) then
            UnitAddAbility( temp, GetId('T201') )
            SetUnitAbilityLevel(temp, GetId('T201'), 3)
        end
    elseif(nil ~= HasItem(unit, GetId('i251'))) then
        UnitAddAbility( temp, GetId('T086') )
        SetUnitAbilityLevel(temp, GetId('T086'), 2)
        if(IsUnitType(temp, UNIT_TYPE_MELEE_ATTACKER)) then
            UnitAddAbility( temp, GetId('T201') )
            SetUnitAbilityLevel(temp, GetId('T201'), 2)
        end
    elseif(nil ~= HasItem(unit, GetId('i245'))) then
        UnitAddAbility( temp, GetId('T086') )
        SetUnitAbilityLevel(temp, GetId('T086'), 1)
        if(IsUnitType(temp, UNIT_TYPE_MELEE_ATTACKER)) then
            UnitAddAbility( temp, GetId('T201') )
            SetUnitAbilityLevel(temp, GetId('T201'), 1)
        end
    end
    --蓝
    if(nil ~= HasItem(unit, GetId('i254')) or nil ~= HasItem(unit, GetId('i337'))) then
        UnitAddAbility( temp, GetId('T087') )
        SetUnitAbilityLevel(temp, GetId('T087'), 3)
    elseif(nil ~= HasItem(unit, GetId('i253'))) then
        UnitAddAbility( temp, GetId('T087') )
        SetUnitAbilityLevel(temp, GetId('T087'), 2)
    elseif(nil ~= HasItem(unit, GetId('i247'))) then
        UnitAddAbility( temp, GetId('T087') )
        SetUnitAbilityLevel(temp, GetId('T087'), 1)
    end

    local item 
    item = HasItem(unit, GetId('i337')) 
    if(nil ~= item) then
        SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) + 1.2 )
    else
        item = HasItem(unit, GetId('i243')) or HasItem(unit, GetId('i249')) or HasItem(unit, GetId('i250')) 
        if(nil ~= item) then
            SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) + 0.4 )
        end
        item = HasItem(unit, GetId('i245')) or HasItem(unit, GetId('i251')) or HasItem(unit, GetId('i252')) 
        if(nil ~= item) then
            SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) + 0.4 )
        end
        item = HasItem(unit, GetId('i247')) or HasItem(unit, GetId('i253')) or HasItem(unit, GetId('i254')) 
        if(nil ~= item) then
            SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) + 0.4 )
        end
        if(nil ~= HasItem(unit, GetId('i240'))) then
            SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) + 0.3 )
        end
        if(nil ~= HasItem(unit, GetId('i242'))) then
            SetUnitState( temp, ConvertUnitState(0x51), GetUnitState( temp, ConvertUnitState(0x51) ) + 0.2 )
        end
    end

    --DisplayTextToForce(GetPlayersAll(), ".." .. GetUnitState( temp, ConvertUnitState(0x51) ))
end
local japi = require "jass.japi"
function i240_254_Damage(attacker, realAtker, defUnit)
    --local item = HasItem(unit, GetId('i250'))
    local damage = japi.GetEventDamage(0)
    local level = 0
    --红
    if(IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        level = GetUnitAbilityLevel(attacker, GetId('T085'))
        if(0 < level) then
            local defNum = GetUnitState(defUnit, ConvertUnitState(0x20))
            local Subdef = defNum * (0.1 + level * 0.1)
            if(0 > Subdef) then
                Subdef = 0
            end
            local addDmg = damage * 0.008 * Subdef
            japi.EXSetEventDamage(0)
            local damageFlag = level * 0.2 + 0.6
            if(GetUnitTypeId(defUnit) == GetId('m999') or GetUnitTypeId(defUnit) == GetId('m998')) then
                damageFlag = damageFlag * 0.2
            end
            --DisplayTextToForce(GetPlayersAll(),damageFlag)
            local redDamage = damage * damageFlag + addDmg
            SetPhyDamagePoint( attacker,0,300,GetUnitX(defUnit),GetUnitY(defUnit),redDamage )
        end
    end
    
    --绿
    level = GetUnitAbilityLevel(attacker, GetId('T086'))
    if(0 < level) then
        local damageFlag = level * 0.2 + 0.4
        local realDamage = GetHeroAgi(realAtker, true) * damageFlag
        if(false == IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
            realDamage = realDamage / 2
        end
        if(1 == Game_Mode) then
            realDamage = realDamage * 2
        end
        SetRealDamage(attacker, defUnit, realDamage)
    end
    --蓝
    level = GetUnitAbilityLevel(attacker, GetId('T087'))
    if(0 < level) then
        local flag = 15
        local damageFlag = level * 4 + 2
        if(false == IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
            flag = 7
            damageFlag = damageFlag / 2
        end
        if(flag > GetRandomInt(1, 100)) then
            if(true == TxShow) then
                CreateEffAtLoc("Abilities\\Weapons\\SteamTank\\SteamTankImpact.mdl", GetUnitLoc(defUnit), 1, 2)
            end
            local magicDamage = (GetUnitState(attacker, ConvertUnitState(0x12)) + GetUnitState(attacker, ConvertUnitState(0x13))) * damageFlag
            if(0 == Game_Mode) then
                magicDamage = magicDamage * 0.5
            end
            SetMagicDamagePoint( attacker,0,400,GetUnitX(defUnit),GetUnitY(defUnit),magicDamage )
        end
    end
end