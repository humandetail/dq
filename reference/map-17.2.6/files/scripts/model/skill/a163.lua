local A163_timer = {}
A163_unit ={}

local function A163_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A163_timer)
    local unit = A163_unit[index]
    DestroyTimer(timer)
    SetUnitState(unit, ConvertUnitState(0x25), GetUnitState(unit, ConvertUnitState(0x25)) + 0.2 )
    A163_timer[index] = nil
    A163_unit[index] = nil
end

function A163_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A163'))
    local point = GetUnitLoc(unit)
    local A163_Dur = 0
    if(6 == skillLv)then
        A163_Dur = 6
    elseif( 0 < skillLv and skillLv < 6)then
        A163_Dur = 2.5 + 0.5 * skillLv
    end
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G072')) then
        CreateEffByUnit("H120.mdx", unit, "origin", A163_Dur)
    end
    local timer = CreateTimer()
    TimerStart(timer, A163_Dur, false, A163_Over)
    A163_timer[index] = timer
    A163_unit[index] = unit
    SetUnitState( unit, ConvertUnitState(0x25), GetUnitState(unit, ConvertUnitState(0x25)) - 0.2 )
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T171', GetUnitAbilityLevel(unit, GetId('A163')), 0.5 )
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "bloodlust", unit )
    -- DisplayTextToForce(GetPlayersAll(), "A163_Dur"..  A163_Dur)
end

function A163_Debuff_Dur(attacker,damage)
    --[[ local skillLv = GetUnitAbilityLevel(attacker, GetId('A163'))
    local A163_Buff = 0
    damage = damage * 0.8    ]]  
    return damage * 0.8
end