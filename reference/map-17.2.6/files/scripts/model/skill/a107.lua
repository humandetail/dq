local japi = require "jass.japi"

local A107_Timer = {}
local A107_Count = {}

local A107_Int = {}

local function CD_time_Handler( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A107_Timer)
    local unit = Tower_ALL[index]
    local count = A107_Count[index]
    count = 15 - count
    --GetArrRealLen(Player_Index_Arr)
    if(8 > count) then
        count = 8
    end
    if(nil ~= unit) then
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A107')), 1, count)
    end
    DestroyTimer(timer)
    A107_Timer[index] = nil
    A107_Count[index] = 0
end

function A107_Action(unit)
    local effName = "CoaThunder.mdx"
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G048')) then
        CreateEffAtLoc("ZS_SKILL1.mdx", GetUnitLoc(unit), 0.5,1)
        effName = "ZS_SKILL2.mdx"
    end
    local level = GetUnitAbilityLevel(unit, GetId('A107'))
    local Distance
    local Damage
    --英雄的额外伤害
    local HeroDamage
    --系数
    local ratio 
    local defUnit 
    local loc_x
    local loc_y
    local hasA = Has_A_Item(unit)
    local tarNum = 0
    local unitGtemp
    local temp
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        loc_x = GetUnitX(defUnit)
        loc_y = GetUnitY(defUnit)
        --英雄所受的伤害
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and UnitIsHero(defUnit)) then
            if(GetUnitTypeId(defUnit) == GetId('m999') or GetUnitTypeId(edfUnit) == GetId('m998')) then
                ratio = 0.5
            else
                --根据距离算出系数
                Distance = GetDistance(unit, defUnit )
                if (1500 > Distance) then 
                    ratio = 1
                else
                    ratio = 300 / ( Distance - 1000 + 350 )
                    if(0 == Game_Mode) then
                        unitGtemp = CreateGroup()
                        GroupEnumUnitsInRange(unitGtemp, loc_x, loc_y, 1200, null)
                        for _ in _loop_() do
                            temp = FirstOfGroup(unitGtemp)
                            if (nil == temp) then break end
                            GroupRemoveUnit(unitGtemp, temp)
                            if(UnitIsPlayer(temp) and false == IsUnitOwnedByPlayer(temp, GetOwningPlayer(unit)) 
                                and 0 < GetUnitState(temp,UNIT_STATE_LIFE) and false == IsWorker(temp) and false == IsBOX(temp) and false == IsTemp(temp)) then
                                ratio = 0.03
                                break
                            end
                        end
                        GroupClear(unitGtemp)
                        DestroyGroup(unitGtemp)
                    end
                end
            end
            --在雷云里的单位伤害加倍
            if GetUnitAbilityLevel(defUnit, GetId('B284')) or GetUnitAbilityLevel(defUnit, GetId('B285')) then
                ratio = ratio * 2
            end
            Damage = 4000 + 2000 * level 
            SetMagicDamagePoint( unit,0,200,loc_x,loc_y,Damage * ratio )
            tarNum = tarNum + 1
            --有神杖的时候造成斩杀伤害
            if(hasA) then
                HeroDamage = (GetUnitState(defUnit,UNIT_STATE_MAX_LIFE) - GetUnitState(defUnit,UNIT_STATE_LIFE)) * 0.1
                if (2 == Game_Mode) then
                    HeroDamage = HeroDamage * 0.1
                end

                if(IsShopBoss(defUnit)) then
                    HeroDamage = HeroDamage * 0.5
                end
                SetRealDamage(unit, defUnit, HeroDamage * ratio)
            end
            -- DisplayTextToForce(GetPlayersAll(),ratio)
            if(true == TxShow) then
                CreateEffAtLoc(effName, GetUnitLoc(defUnit), 0.5,1)
            end
        end
    end
    if(0 < tarNum) then
        local timer = CreateTimer()
        local index = GetUnitUserData(unit)
        TimerStart(timer, 0.1, false, CD_time_Handler)
    --    local index = AddArrAny(A107_Timer, timer)
        A107_Count[index] = tarNum
        A107_Timer[index] = timer
        
        if nil == A107_Int[index] then
            A107_Int[index] = 0
        end
        --每级静电场增加100点固定智力
        local maxIntAdd = GetUnitAbilityLevel(unit, GetId('A105')) * 100
        if A107_Int[index] < maxIntAdd then
            local addInt = tarNum * 2
            A107_Int[index] = A107_Int[index] + addInt
            SetHeroInt( unit, GetHeroInt(unit, false) + addInt, true )
            CreateTextTagByUnit("静电反馈：智力+"..addInt, 0.03, unit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
end