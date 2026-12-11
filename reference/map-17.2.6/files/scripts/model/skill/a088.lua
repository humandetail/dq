local japi = require 'jass.japi'
A088_Units = {}
A088_Timer = {} 
A088_Value = {}
--学习坚毅不屈永久增加力量
function A088_Study(skillUnit)
    local HeroStr = GetHeroStr(skillUnit, false)
    SetHeroStr( skillUnit, HeroStr + 25, false )
end

--使用坚毅不屈增加力量buff
function A088_Action(skillUnit,skillType)
    local HeroStr = GetHeroStr(skillUnit)
    local skillLv = GetUnitAbilityLevel(skillUnit, skillType)
    local value = 5*skillLv
    --A杖效果判定
    if(Has_A_Item(skillUnit)) then
        value = 20*skillLv
    end
    local point = GetUnitLoc(skillUnit)
    local unit
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local index
    local timer
    local Skilllevel = 0
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        --不是敌人 IsUnitType(unit, UNIT_TYPE_RANGED_ATTACKER) 
        if(IsUnitOwnedByPlayer(unit, Player(11)) == false and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and false == IsWorker(unit) and false == IsBOX(unit) and IsUnitType(unit, UNIT_TYPE_HERO)) then
            index = IsInTable(unit, Tower_ALL)
            timer = A088_Timer[index]
            -- 如果这个没加力量或者加的力量比以前少 则换个更强的
            if(A088_Value[index] == nil or value >= A088_Value[index]) then
                if(timer ~= nil) then
                    A088_End(timer)
                end
                timer = CreateTimer()
                TimerStart(timer, 10, false, A088_Time_Over)
                A088_Timer[index] = timer
                A088_Units[index] = unit
                A088_Value[index] = value
                -- DisplayTextToForce(GetPlayersAll(), "进入逻辑"..value)
                -- SetHeroStr(unit,GetHeroStr(unit, false) + value, true)
                Skilllevel = skillLv
                if(Has_A_Item(skillUnit)) then
                    Skilllevel = skillLv + 6
                end
                UnitAddAbility( unit, GetId('T291') )
                UnitMakeAbilityPermanent( unit, true, GetId("T291") )
                SetUnitAbilityLevel(unit, GetId('T291'),Skilllevel)
                -- DisplayTextToForce(GetPlayersAll(), "力量增加"..value)
                local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T095', 1, 1 )
                SetUnitUserData(temp, index)  
                IssueTargetOrder( temp, "innerfire", unit )
            end
            
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A088_Time_Over()
    local timer = GetExpiredTimer()
    A088_End(timer)
end

--坚毅不屈buff效果结束
function A088_End(timer)
    local index = IsInTable(timer, A088_Timer)
    local value = A088_Value[index]
    local unit  = A088_Units[index]
    -- SetHeroStr(unit,GetHeroStr(unit, false) - value, true)
    UnitRemoveAbility( unit, GetId('T291') )
    DestroyTimer(timer)
    A088_Value[index] = nil
    A088_Units[index] = nil
    A088_Timer[index] = nil
end