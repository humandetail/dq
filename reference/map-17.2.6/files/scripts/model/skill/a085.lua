A085_Timer = {}
A085_Count = {}
function A085_Action(unit,skillTarLoc)
    local time = 70
    local range = 550 
    local skillLv = GetUnitAbilityLevel(unit, GetId('A085'))
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)  
    local HeroInt = GetHeroInt(unit, false) 
    if(Has_A_Item(unit)) then
        local addCount = 0
        local a083Lv = GetUnitAbilityLevel(unit, GetId('A083'))
        local index = IsInTable(unit, Tower_ALL)
        local point = GetUnitLoc(unit)
        local defUnit
        local unitG = CreateGroup()
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
        for _ in _loop_() do
            defUnit = FirstOfGroup(unitG)
            if (nil == defUnit) then break end
            GroupRemoveUnit(unitG, defUnit)
            if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
                addCount = addCount + a083Lv
            end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
        SetHeroInt( unit, HeroInt + addCount, true )
        local timer = CreateTimer()
        TimerStart(timer, time, false, A085_time_end)
        local timerArr = A085_Timer[index]
        local coutArr = A085_Count[index]
        if(nil == timerArr) then
            timerArr = {}
        end
        if(nil == coutArr) then
            coutArr = {}
        end
        AddArrAny(timerArr, timer)
        AddArrAny(coutArr, addCount)
        A085_Timer[index] = timerArr
        A085_Count[index] = coutArr
    end 
    HeroInt = GetHeroInt(unit, true) 
    local flag = 0
    if(1 == skillLv) then
        flag = 6
    elseif(2 == skillLv) then
        flag = 10
    elseif(3 == skillLv) then
        flag = 14
    elseif(4 == skillLv) then
        flag = 18
    elseif(5 == skillLv) then
        flag = 22
    elseif(6 == skillLv) then
        flag = 30
    end
    local damage = HeroInt * flag
    local Eff_Name = "ShenZhiZhiShi.mdx"
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G069')) then 
            Eff_Name = "New_SZZS.mdx"
        elseif(GetUnitTypeId(unit) == GetId('G326')) then 
            Eff_Name = "Hero_ObsidianDestroyer_N1S_C_Target_2.mdx"
           -- CreateEffAtLoc("Hero_ObsidianDestroyer_N1S_T_Target.mdx", skillTarLoc, 1,3.5)
        end
        CreateEffAtLoc(Eff_Name, skillTarLoc, 1,1)
    end
    SetMagicDamagePoint( unit,0,range,loc_x,loc_y,damage )
end

function A085_time_end()
    local timer = GetExpiredTimer()
    local timerArr = nil
    local heroIndex = 0
    local timerIndex = 0
    for i,v in pairs(A085_Timer) do
        timerArr = A085_Timer[i]
        timerIndex = IsInTable(timer, timerArr)
        if(-1 ~= timerIndex) then
            heroIndex = i
            break
        end
    end
    if(0 == heroIndex) then
        return
    end
    local attacker = Tower_ALL[heroIndex]
    local count = A085_Count[heroIndex][timerIndex]
    if(nil ~= attacker) then
        local HeroInt = GetHeroInt(attacker, false)
        SetHeroInt( attacker, HeroInt - count, true )
    end
    DestroyTimer(timer)
    A085_Count[heroIndex][timerIndex] = nil
    A085_Timer[heroIndex][timerIndex] = nil
end