local function A056_Time_end(unit)
    if nil == unit then
        return
    end
    AddUnitAnimationProperties( unit, "spin", false )
end

local function A056_SetDamage(Damage_Unit)
    local level = GetUnitAbilityLevel(Damage_Unit, GetId('A056'))
    local HeroStr = GetHeroStr(Damage_Unit, true)
    local atk = GetUnitState(Damage_Unit, ConvertUnitState(0x12)) + GetUnitState(Damage_Unit, ConvertUnitState(0x13))
    local damage = 0
    if(1 == level) then
        damage = atk + HeroStr * 1
    elseif (2 == level) then
        damage = atk + HeroStr * 1.5
    elseif (3 == level) then
        damage = atk + HeroStr * 2
    elseif (4 == level) then
        damage = atk + HeroStr * 2.5
    elseif (5 == level) then
        damage = atk + HeroStr * 3
    elseif (6 == level) then
        damage = atk + HeroStr * 5
    end
    if(0 == damage) then
        return
    end
    if 0 < GetUnitAbilityLevel(Damage_Unit, GetId('B171')) then
        damage = damage * 1.5
    end
    AddUnitAnimationProperties( Damage_Unit, "spin", true )
    delayTimeRunFunc(A056_Time_end, 0.4, {Damage_Unit})
    if GetUnitTypeId(Damage_Unit) == GetId('G067') then
        CreateEffByUnit("T1837.mdx", Damage_Unit, "origin",0.4)
    end

    local loc_x = GetUnitX(Damage_Unit)
    local loc_y = GetUnitY(Damage_Unit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)

    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetRealDamage(Damage_Unit, unit, damage)
            if(true == TxShow) then
                CreateEffByUnit("Objects\\Spawnmodels\\Critters\\Albatross\\CritterBloodAlbatross.mdl", unit, "origin", 0.5)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A056_Skill( skillunit)
    A056_SetDamage(skillunit)
end

function A056_Action(attacker )
    IssueImmediateOrder( attacker, "stop" )
    A056_SetDamage(attacker)
end

function A056_Get_probability()
    local attacker = GetEventDamageSource()
    local loc_x = GetUnitX(attacker)
    local loc_y = GetUnitY(attacker)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
    local addCount = 0
    local unit
    local temp
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            addCount = addCount + 2
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    -- 无尽下小兵减半下双倍
    if (1 == Game_Mode) then
        addCount = addCount * 2
    end
    local level = GetUnitAbilityLevel(attacker, GetId('A056'))
    local flag = 0
    if(1 == level) then
        flag = 10 + addCount
    elseif (2 == level) then
        flag = 14 + addCount
    elseif (3 == level) then
        flag = 18 + addCount
    elseif (4 == level) then
        flag = 22 + addCount
    elseif (5 == level) then
        flag = 26 + addCount
    elseif (6 == level) then
        flag = 30 + addCount
    end
    return GetRandomInt(0, 100) < flag
end