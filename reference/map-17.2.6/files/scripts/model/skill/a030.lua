A030_Timers = {}
function A030_study( skillUnit, skillType)
    local index = IsInTable(skillUnit, Tower_ALL)
    local timer = A030_Timers[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 1, true, A030_time_round)
    A030_Timers[index] = timer
end

function A030_time_round()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A030_Timers)
    local skillUnit = Tower_ALL[index]
    if(nil == skillUnit) then
        DestroyTimer(timer)
        A030_Timers[index] = nil
    end
    local level = GetUnitAbilityLevel(skillUnit, GetId('A030'))
    local damage = 0
    if(1 == level) then
        damage = 500
    elseif (2 == level) then
        damage = 600
    elseif (3 == level) then
        damage = 700
    elseif (4 == level) then
        damage = 800
    elseif (5 == level) then
        damage = 900
    elseif (6 == level) then
        damage = 1000
    end
    if(0 == damage) then
        return
    end
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local range= 500
    damage = damage + GetHeroInt(skillUnit,true) * 2
    if(Has_A_Item(skillUnit)) then
        range = 1000
        damage = damage * 2
    end
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetMagicDamage( skillUnit, unit, damage )
            if(true == TxShow) then
                local effName = "Abilities\\Spells\\Other\\Doom\\DoomDeath.mdl"
                if(GetUnitTypeId(skillUnit) == GetId('G047')) then
                    effName = "MCXX1.MDX"
                end
                CreateEffByUnit(effName, unit, "origin", 1)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end