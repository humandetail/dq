--计时器
local A225_timer = {}

--学习事件
function A225_study(skillUnit)
    local skillLv = GetUnitAbilityLevel(skillUnit, GetId('A225'))
    local HeroStr = GetHeroStr(skillUnit, false)
    local HeroAgi = GetHeroAgi(skillUnit, false)
    local add_str = skillLv * 15
    local add_agi = skillLv * 15
    SetHeroStr( skillUnit, HeroStr + add_str, false )
    SetHeroAgi( skillUnit, HeroAgi + add_agi, false )
    -- DisplayTextToForce(GetPlayersAll(), "属性增加了： "..HeroAgi)
    --初始化 1级学习
    if 1 == skillLv then
        UnitAddAbility( skillUnit, GetId('A226') )
        UnitAddAbility( skillUnit, GetId('A228') )
        UnitMakeAbilityPermanent( skillUnit, true, GetId("A226") )
        UnitMakeAbilityPermanent( skillUnit, true, GetId("A228") )
    end 
    if 1 < skillLv then
        --敏捷关-开  力量关-开
        local skillArr = {"A226","A227","A228","A229"}
        for i, v in pairs(skillArr) do
            if(GetUnitAbilityLevel(skillUnit, GetId(v)) > 0 ) then
                UnitRemoveAbility( skillUnit, GetId(v) )
                UnitAddAbility( skillUnit, GetId(v) )
                SetUnitAbilityLevel(skillUnit, GetId(v),skillLv)
                UnitMakeAbilityPermanent( skillUnit, true, GetId(v) )
            end
        end
    end
end

local function A225_CleanTimer(index)
    local timer = A225_timer[index]
    DestroyTimer(timer)
    A225_timer[index] = nil
   -- DisplayTextToForce(GetPlayersAll(), "数组清除")
end

--转敏捷触发
local function A225_mj()    
   -- DisplayTextToForce(GetPlayersAll(), "开始转换敏捷 ")
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A225_timer)
    local unit = Tower_ALL[index]
    local HeroStr = GetHeroStr(unit, false)
    local HeroAgi = GetHeroAgi(unit, false)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A225'))
    local count = GetUnitAbilityLevel(unit, GetId('A225'))
    if(count >= HeroStr)  then
        count = HeroStr - 1
    end
    local mana = GetUnitState(unit, UNIT_STATE_MANA)
    if 1 < HeroStr and 0 < GetUnitAbilityLevel(unit,GetId('A227')) and GetUnitState(unit,UNIT_STATE_MANA) > 3 and nil ~= unit and GetUnitState(unit,UNIT_STATE_LIFE) > 500 then
        SetHeroStr( unit, HeroStr - count, true )
        SetHeroAgi( unit, HeroAgi + count, true )
        SetUnitState(unit, UNIT_STATE_MANA, mana - 3)
    else 
        UnitRemoveAbility( unit, GetId('A227') )
        UnitRemoveAbility( unit, GetId('T288') )
        UnitAddAbility( unit, GetId('A226') )
        SetUnitAbilityLevel(unit, GetId('A226'),skillLv)
        UnitMakeAbilityPermanent( unit, true, GetId("A226") )       
        A225_CleanTimer(index)
    end
end

--切换按钮--敏捷关闭》开启
function A225_MJ_off(unit)
    --DisplayTextToForce(GetPlayersAll(), "敏捷关闭》开启 ")
    local skillLv = GetUnitAbilityLevel(unit, GetId('A225'))
    UnitRemoveAbility( unit, GetId('A226') )
    UnitAddAbility( unit, GetId('A227') )
    UnitAddAbility( unit, GetId('T288') )
    SetUnitAbilityLevel(unit, GetId('A227'),skillLv)
    UnitMakeAbilityPermanent( unit, true, GetId("A227") )
    UnitMakeAbilityPermanent( unit, true, GetId("T288") )

    --如果力量转换开了就关掉
    if 0 < GetUnitAbilityLevel(unit,GetId('A229')) then
       -- DisplayTextToForce(GetPlayersAll(), "力量自动开启》关闭 ")
        UnitRemoveAbility( unit, GetId('A229') )
        UnitRemoveAbility( unit, GetId('T287') )
        UnitAddAbility( unit, GetId('A228') )
        SetUnitAbilityLevel(unit, GetId('A228'),skillLv)
        UnitMakeAbilityPermanent( unit, true, GetId("A228") )
    end
    local index = GetUnitUserData(unit)
    local timer = A225_timer[index]
    if(nil ~= timer) then
        A225_CleanTimer(index)
    end
    timer = CreateTimer()
    A225_timer[index] = timer
    TimerStart(timer, 0.1, true, A225_mj)

end

--切换按钮--敏捷开启》关闭
function A225_MJ_on(unit)
   -- DisplayTextToForce(GetPlayersAll(), "敏捷开启》关闭 ")
    local skillLv = GetUnitAbilityLevel(unit, GetId('A225'))
    UnitRemoveAbility( unit, GetId('A227') )
    UnitRemoveAbility( unit, GetId('T288') )
    UnitAddAbility( unit, GetId('A226') )
    SetUnitAbilityLevel(unit, GetId('A226'),skillLv)
    UnitMakeAbilityPermanent( unit, true, GetId("A226") )
end

--转力量触发
local function A225_ll()    
   -- DisplayTextToForce(GetPlayersAll(), "开始转换力量 ")
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A225_timer)
    local unit = Tower_ALL[index]
    local HeroStr = GetHeroStr(unit, false)
    local HeroAgi = GetHeroAgi(unit, false)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A225'))
    local count = GetUnitAbilityLevel(unit, GetId('A225'))
    if(count >= HeroAgi)  then
        count = HeroAgi - 1
    end
    local mana = GetUnitState(unit, UNIT_STATE_MANA)
    if 1 < HeroAgi and 0 < GetUnitAbilityLevel(unit,GetId('A229')) and GetUnitState(unit,UNIT_STATE_MANA) > 3 and nil ~= unit then
        SetHeroStr( unit, HeroStr + count, true )
        SetHeroAgi( unit, HeroAgi - count, true )
        SetUnitState(unit, UNIT_STATE_MANA, mana - 3)
    else 
        UnitRemoveAbility( unit, GetId('A229') )
        UnitRemoveAbility( unit, GetId('T287') )
        UnitAddAbility( unit, GetId('A228') )
        SetUnitAbilityLevel(unit, GetId('A228'),skillLv)
        UnitMakeAbilityPermanent( unit, true, GetId("A228") )       
        A225_CleanTimer(index)
    end
end
--切换按钮--力量关闭》开启
function A225_LL_off(unit)
   -- DisplayTextToForce(GetPlayersAll(), "力量关闭》开启 ")
    local skillLv = GetUnitAbilityLevel(unit, GetId('A225'))
    UnitRemoveAbility( unit, GetId('A228') )
    UnitAddAbility( unit, GetId('A229') )
    UnitAddAbility( unit, GetId('T287') )
    SetUnitAbilityLevel(unit, GetId('A229'),skillLv)
    UnitMakeAbilityPermanent( unit, true, GetId("A229") )
    UnitMakeAbilityPermanent( unit, true, GetId("T287") )

    --如果敏捷转换开了就关掉
    if 0 < GetUnitAbilityLevel(unit,GetId('A227')) then
       -- DisplayTextToForce(GetPlayersAll(), "敏捷自动开启》关闭 ")
        UnitRemoveAbility( unit, GetId('A227') )
        UnitRemoveAbility( unit, GetId('T288') )
        UnitAddAbility( unit, GetId('A226') )
        SetUnitAbilityLevel(unit, GetId('A226'),skillLv)
        UnitMakeAbilityPermanent( unit, true, GetId("A226") )
    end

    local index = GetUnitUserData(unit)
    local timer = A225_timer[index]
    if(nil ~= timer) then
        A225_CleanTimer(index)
    end
    timer = CreateTimer()
    A225_timer[index] = timer
    TimerStart(timer, 0.1, true, A225_ll)
end

--切换按钮--力量开启》关闭
function A225_LL_on(unit)
   -- DisplayTextToForce(GetPlayersAll(), "力量开启》关闭")
    local skillLv = GetUnitAbilityLevel(unit, GetId('A225'))
    UnitRemoveAbility( unit, GetId('A229') )
    UnitRemoveAbility( unit, GetId('T287') )
    UnitAddAbility( unit, GetId('A228') )
    SetUnitAbilityLevel(unit, GetId('A228'),skillLv)
    UnitMakeAbilityPermanent( unit, true, GetId("A228") )
end
