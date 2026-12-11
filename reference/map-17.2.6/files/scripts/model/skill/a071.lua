A071_Units = {}
A071_UnitsID = {}
A071_Timer = {} 
A071_Value = {}
A071_ValueAAA = {}
function A071_Action(skillUnit,skillType)
    local HeroAgi = GetHeroAgi(skillUnit, true)
    local skillLv = GetUnitAbilityLevel(skillUnit, skillType)
    local value = math.floor(HeroAgi*skillLv/10)
    local valueAAA = 100 -- A杖的100敏捷分享
    local point = GetUnitLoc(skillUnit)
    local unit
    local loc_x = GetUnitX(skillUnit)
    local loc_y = GetUnitY(skillUnit)
    local unitG = CreateGroup()
    local index
    local timer 
    local A071_Temp
    A071_Temp = "T065"
    if (true == TxShow and GetUnitTypeId(skillUnit) == GetId('G066') ) then
        A071_Temp = 'T147'
    end
    if (true == TxShow and GetUnitTypeId(skillUnit) == GetId('G073') ) then
        A071_Temp = 'T262'
    end
    local anyValue --临时用来存储攻击值，因为非英雄减半
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        --不是敌人 不是近战  IsUnitType(unit, UNIT_TYPE_RANGED_ATTACKER) 
        if(IsUnitOwnedByPlayer(unit, Player(11)) == false and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and false == IsUnitType(unit, UNIT_TYPE_MELEE_ATTACKER) and false == IsWorker(unit) and false == IsBOX(unit) ) then
            index = IsInTable(unit, Tower_ALL)
            timer = A071_Timer[index]
            -- 如果这个没加攻击或者加的攻击比以前少 则换个更强的
            if(IsUnitType(unit, UNIT_TYPE_HERO))
            then
                anyValue = value
            else
                anyValue = math.ceil(value / 2)
            end
            if(A071_Value[index] == nil or anyValue >= A071_Value[index]) then
                if(timer ~= nil) then
                    A071_End(timer)
                end
                timer = CreateTimer()
                TimerStart(timer, 10, false, A071_Time_Over)
                A071_Timer[index] = timer
                A071_Units[index] = unit
                A071_Value[index] = anyValue
                A071_UnitsID[index] = GetUnitTypeId(unit)
               -- DisplayTextToForce(GetPlayersAll(), "进入逻辑"..value)
                --A杖分享敏捷
                A071_ValueAAA[index] = 0
                if(Has_A_Item(skillUnit) and IsUnitType(unit, UNIT_TYPE_HERO))then
                    A071_ValueAAA[index] = valueAAA
                    -- SetHeroAgi(unit,GetHeroAgi(unit, false) + valueAAA, true)
                    
                UnitAddAbility( unit, GetId('T290') )
                UnitMakeAbilityPermanent(unit, true, GetId("T290"))
                end
                SetUnitState(unit, ConvertUnitState(0x12), GetUnitState(unit, ConvertUnitState(0x12)) + anyValue)
                
                local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, A071_Temp, 1, 1 )
                SetUnitUserData(temp, index)  
                IssueTargetOrder( temp, "innerfire", unit )
            end            
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)
end

function A071_Time_Over()
    local timer = GetExpiredTimer()
    A071_End(timer)
end

function A071_End(timer)
    local index = IsInTable(timer, A071_Timer)
    local value = A071_Value[index]
    local valueAAA = A071_ValueAAA[index]
    local unit  = A071_Units[index]
    --修改一个很奇怪的变身负攻BUG 其实和A杖无关应该却异常相关了
    if(A071_UnitsID[index] == GetUnitTypeId(unit)) then
        SetUnitState(unit, ConvertUnitState(0x12), GetUnitState(unit, ConvertUnitState(0x12)) - value)
       --DisplayTextToForce(GetPlayersAll(), "进入逻辑")
    end

    if(valueAAA > 0)then
        -- SetHeroAgi(unit,GetHeroAgi(unit, false) - valueAAA, true)
        
        UnitRemoveAbility( unit, GetId('T290') )
    end
    DestroyTimer(timer)
    A071_Value[index] = nil
    A071_Units[index] = nil
    A071_Timer[index] = nil
    A071_ValueAAA[index] = nil
    A071_UnitsID[index] = nil
end