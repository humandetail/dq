A091_DefUnits = {}
A091_Timer = {} 
A091_SkillUnit = {}
function A091_Action(unit,defUnit)
    local index = IsInTable(defUnit, A091_DefUnits)
    if(index == -1)then
        index = AddArrUnit(A091_DefUnits,defUnit)
    end
    local timer = A091_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 10, false, A091_Time_Over)
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\NightElf\\FaerieFire\\FaerieFireTarget.mdl", defUnit, "overhead", 10)
    end
    A091_Timer[index] = timer
    A091_SkillUnit[index] = unit
end

function A091_AddMoney(unit,defUnit)
    if(nil == unit) then
        return
    end
    local index = IsInTable(defUnit, A091_DefUnits)
    if(index == -1)then
        return
    end
    local skillUnit = A091_SkillUnit[index] 
    local level = GetUnitAbilityLevel(skillUnit, GetId('A091'))
    local timer = A091_Timer[index]
    if(nil ~= timer) then
        A091_End(timer)
    end
    --DisplayTextToForce(GetPlayersAll(), "打到钱了")
    local addMoney = 0
    if(0 == level) then
        return
    end
    if(1 == level) then
        addMoney = GetRandomInt(10,50)
    elseif(2 == level) then 
        addMoney = GetRandomInt(15,60)
    elseif(3 == level) then
        addMoney = GetRandomInt(20,70)
    elseif(4 == level) then
        addMoney = GetRandomInt(25,80)
    elseif(5 == level) then
        addMoney = GetRandomInt(30,90)
    elseif(6 == level) then
        addMoney = GetRandomInt(50,110)
    end

    if (UnitIsHero(defUnit)) then
        addMoney = addMoney * 6
    end

    if (1 == Game_Mode) then
        addMoney = addMoney/2
    end
    addMoney = math.floor( addMoney )
    CreateTextByUnit("赏金+ " .. addMoney, 0.025, skillUnit, 1, 255, 204, 0)

    --追踪术所得的金币统计
    local player = GetOwningPlayer(skillUnit)
    UpDate_GetGold_Arr(GetPlayerId(player),"追踪术",GetUnitName(skillUnit),addMoney)

    SetPlayerState( player, PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(player, PLAYER_STATE_RESOURCE_GOLD) + addMoney )
end

function A091_Time_Over( )
    local timer = GetExpiredTimer()
    A091_End(timer)
end

function  A091_End(timer)
    local index = IsInTable(timer, A091_Timer)
    DestroyTimer(timer)
    A091_SkillUnit[index] = nil
    A091_DefUnits[index] = nil
    A091_Timer[index] = nil
end