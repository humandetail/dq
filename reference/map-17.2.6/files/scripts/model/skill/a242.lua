local A242_Timer = {}

local function A242_Timer_End(time)
    local index = IsInTable(time, A242_Timer)
    DestroyTimer(time)
    A242_Timer[index] = nil
end

local function A242_damage()
    local time = GetExpiredTimer()
    local index = IsInTable(time, A242_Timer)
    local unit = Tower_ALL[index]
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local level = GetUnitAbilityLevel(unit, GetId('A242'))
    local damage = atk * level / 4
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local point = GetUnitLoc(unit)
    local tempname = "T411"
    if(GetUnitTypeId(unit) == GetId('G082')) then
        tempname = "T422"
    end
    SetMagicDamagePoint( unit,0,500,loc_x,loc_y,damage )
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempname, level, 1 )
    IssueImmediateOrder( temp, "stomp" )
    A242_Timer_End(time) 
end

function A242_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local time  = A242_Timer[index]
    if(nil ~= time) then
        A242_Timer_End(time)
    end
    time = CreateTimer()
    TimerStart(time, 0.1, false, A242_damage)
    A242_Timer[index] = time
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G081')) then
        CreateEffAtLoc("T1808.mdx", point, 1, 1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('G082')) then
        CreateEffAtLoc("AZ_ESFrost_C1_Caster.mdx", point, 0.1, 1)
    else
        CreateEffAtLoc("Abilities\\Spells\\Orc\\WarStomp\\WarStompCaster.mdl", point, 1, 1)
    end
end