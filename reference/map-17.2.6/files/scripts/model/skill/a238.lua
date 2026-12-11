local japi = require 'jass.japi'
local A238_Count = {}
local A238_Temp1 = {}
local A238_Temp2 = {}
local A238_Temp3 = {}
local A238_Temp4 = {}
local A238_TempTimer = {}

--弱风buff伤害
local ruoFengBuff1 = 120
local ruoFengBuff2 = 240

local function A238_Number_End(index)
    local timer = A238_TempTimer[index]
    DestroyTimer(timer)
    local temp1 = A238_Temp1[index]
    if(nil ~= temp1) then
        SetUnitAnimationByIndex( temp1,10)
    end
    local temp2 = A238_Temp2[index]
    if(nil ~= temp2) then
        SetUnitAnimationByIndex( temp2,10)
    end
    local temp3 = A238_Temp3[index]
    if(nil ~= temp3) then
        SetUnitAnimationByIndex( temp3,10)
    end
    local temp4 = A238_Temp4[index]
    if(nil ~= temp4) then
        SetUnitAnimationByIndex( temp4,10)
    end
    A238_TempTimer[index] = nil
end

local function A238_Number_Hide()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A238_TempTimer)
    A238_Number_End(index)
end

function A238_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local position = GetUnitLoc(unit)
    local temp
    local tempname = 'T405'
    local skinmodel = 1
    if(GetUnitTypeId(unit) == GetId('G091')) then
        tempname = 'T429'
        skinmodel = 2
    end
    if(Has_A_Item(unit)) then
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
        local tarUnit 
        local unitG = CreateGroup()
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 390, null)
        for _ in _loop_() do
            tarUnit = FirstOfGroup(unitG)
            if (nil == tarUnit) then break end
            GroupRemoveUnit(unitG, tarUnit)
            if (0 < GetUnitState(tarUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(tarUnit, Player(11))) then
                temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, tempname, 1, 1,"q059")
                SetUnitUserData(temp, index)
                IssueTargetOrder(temp, "chainlightning", tarUnit)
                if(2 == skinmodel) then
                    CreateEffAtLoc("Hero_DemonWitch_N1S_F_Target.mdx", GetUnitLoc(tarUnit), 1, 1.5) 
                end
            end
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
    else
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, tempname, 1, 1,"q059")
        SetUnitUserData(temp, index)
        IssueTargetOrder(temp, "chainlightning", defUnit)
        if(2 == skinmodel) then
            CreateEffAtLoc("Hero_DemonWitch_N1S_F_Target.mdx", GetUnitLoc(defUnit), 1, 1.5) 
        end
    end
end

function A238_damage(unit,temp,defUnit)
    --japi.EXSetEventDamage(0)
    local index = GetUnitUserData(unit)
    local position = GetUnitLoc(unit)
    local LayerNumber = A238_Count[index]
    if(nil == LayerNumber)then
        LayerNumber = 0
    end
    local damage = 0
    local defUnitLife = GetUnitState(defUnit, UNIT_STATE_LIFE)
    local level = GetUnitAbilityLevel(unit, GetId('A238'))
   -- DisplayTextToForce(GetPlayersAll(), "攻击")
    local rate = 0.06
    if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
        rate = 0.01
    end
    local ruofengBuffDamage = ruoFengBuff1
    if 0 ~= Game_Mode then
        ruofengBuffDamage = ruoFengBuff2
    end
    damage = defUnitLife * rate + LayerNumber * ruofengBuffDamage + level * 500 + 1000

    japi.EXSetEventDamage(damage)
end

function A238_skill(unit,deathUnit)
    local index = GetUnitUserData(unit)
    if(nil == A238_Count[index]) then
        A238_Count[index] = 0
    end
    local addCount = 2
    if(UnitIsHero(deathUnit)) then
        addCount = 10
    end
    A238_Count[index] = A238_Count[index] + addCount
    if(998 < A238_Count[index])then
        A238_Count[index] = 998
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    --显示数字的计算
    local thousandNum = math.modf(A238_Count[index]/1000)
    local hundredNum = math.fmod(math.modf(A238_Count[index]/100),10)
    local tensNum = math.fmod(math.modf(A238_Count[index]/10),10)
    local singleNum = math.fmod(A238_Count[index],10)
    --显示的个位数字
    local temp1 = A238_Temp1[index]
    if(nil == temp1) then
        temp1 = CreateUnit( GetOwningPlayer(unit), GetId('q061'), loc_x, loc_y, 0)
    end
    SetUnitAnimationByIndex(temp1, singleNum)
    SetUnitPosition(temp1, loc_x+20, loc_y)
    A238_Temp1[index] = temp1
    --显示的十位数字
    local temp2 = A238_Temp2[index]
    if(nil == temp2 and 10 <= A238_Count[index]) then
        temp2 = CreateUnit( GetOwningPlayer(unit), GetId('q061'), loc_x, loc_y, 0)
    end
    if(nil ~= temp2 and 10 <= A238_Count[index])then
        SetUnitAnimationByIndex(temp2, tensNum)
        SetUnitPosition(temp2, loc_x-10, loc_y)
        A238_Temp2[index] = temp2
    end
    --显示的百位数字
    local temp3 = A238_Temp3[index]
    if(nil == temp3 and 100 <= A238_Count[index]) then
        temp3 = CreateUnit( GetOwningPlayer(unit), GetId('q061'), loc_x, loc_y, 0)
    end
    if(nil ~= temp3 and 100 <= A238_Count[index])then
        SetUnitAnimationByIndex(temp3, hundredNum)
        SetUnitPosition(temp3, loc_x-40, loc_y)
        A238_Temp3[index] = temp3
    end
    --显示的千位数字
    local temp4 = A238_Temp4[index]
    if(nil == temp4 and 1000 <= A238_Count[index]) then
        temp4 = CreateUnit( GetOwningPlayer(unit), GetId('q061'), loc_x, loc_y, 0)
    end
    if(nil ~= temp4 and 1000 <= A238_Count[index])then
        SetUnitAnimationByIndex(temp4, thousandNum)
        SetUnitPosition(temp4, loc_x-70, loc_y)
        A238_Temp4[index] = temp4
    end

    local tempTimer = A238_TempTimer[index]
    if(nil ~= tempTimer) then
        DestroyTimer(tempTimer)
    end
    tempTimer = CreateTimer()
    TimerStart(tempTimer, 5, false, A238_Number_Hide)
    A238_TempTimer[index] = tempTimer
    -- local level = GetUnitAbilityLevel(unit, GetId('A238'))
    -- local shanghai = A238_Count[index] * 200
    -- japi.EXSetAbilityDataString(japi.EXGetUnitAbility(unit, GetId('A238')), level, 215, "死亡一指[|cffffcc00R|r] - [|cffffcc00等级".. level.."|r]|n-现在额外伤害为：|cffffcc00"..shanghai.."|r")
end

function A238_time_end(unit)
    local index = GetUnitUserData(unit)
    local temp1 = A238_Temp1[index]
    local temp2 = A238_Temp2[index]
    local temp3 = A238_Temp3[index]
    local temp4 = A238_Temp4[index]
    UnitApplyTimedLife(temp1, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp2, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp3, GetId("BHwe"), 0.1)
    UnitApplyTimedLife(temp4, GetId("BHwe"), 0.1)
    A238_Temp1[index] = nil
    A238_Temp2[index] = nil
    A238_Temp3[index] = nil
    A238_Temp4[index] = nil
    A238_Count[index] = nil
end

-- function A238_study(unit)
--     local index = GetUnitUserData(unit)
--     local level = GetUnitAbilityLevel(unit, GetId('A238'))
--     local damage = A238_Count[index]
--     if(nil == damage)then
--         damage = 0
--     end
--     local shanghai = damage * 200
--     japi.EXSetAbilityDataString(japi.EXGetUnitAbility(unit, GetId('A238')), level, 215, "死亡一指[|cffffcc00R|r] - [|cffffcc00等级".. level.."|r]|n-现在额外伤害为：|cffffcc00"..shanghai.."|r")
-- end

-- function YDWESetUnitAbilityDataString takes unit u,integer abilcode,integer level,integer data_type,string value returns boolean
--     return EXSetAbilityDataString(EXGetUnitAbility(u, abilcode), level, data_type, value)
--    endfunction