
local i173_Timer = {} 
local i173_Unit = {} 
local function i173_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i173_Timer)
    DestroyTimer(timer)
    i173_Timer[index] = nil
    i173_Unit[index] = nil
end

function i173_Action(attacker, defUnit)
    local index = IsInTable(attacker, i173_Unit)
    if(-1 ~= index) then
        return
    end
    index = AddArrAny(i173_Unit, attacker)
    local timer = i173_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.1, false, i173_Time_Over)
    i173_Timer[index] = timer
    
    local randomFlag = 0
    local level = 1
    if(HasItem(attacker, GetId('i173'))) then
        level = 1
        randomFlag = 15
    elseif (HasItem(attacker, GetId('i177'))) then
        level = 2
        randomFlag = 25
    elseif (HasItem(attacker, GetId('i441'))) then
        level = 3
        randomFlag = 30
    end
    if(randomFlag < GetRandomInt( 1, 100 )) then
        return
    end
    local point = GetUnitLoc(attacker)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T048', level, 1 )
    SetUnitUserData(temp, GetUnitUserData(attacker))
    IssueTargetOrder( temp, "chainlightning", defUnit)
end