local japi = require 'jass.japi'
function H068_Damage(realAtker,attacker, defUnit)
    --超震声波马甲
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q084'))
    then
        A301_Damage(realAtker, defUnit)
    end

    --强袭飓风马甲
    if(nil ~= realAtker and GetUnitTypeId(attacker) == GetId('q082'))
    then
        A299_Damage(realAtker, defUnit)
    end

    --法术伤害相关加减
    if(isMagicDamage(japi.EXGetEventDamageData(4))) then
        --幽灵漫步
        if(0 < GetUnitAbilityLevel(attacker, GetId('T478')) or 0 < GetUnitAbilityLevel(attacker, GetId('T485'))) then
            local thunderLv = GetUnitAbilityLevel(attacker, GetId('A286'))
            local flag = thunderLv * 0.02 + 1.13
            japi.EXSetEventDamage(japi.GetEventDamage(0) * flag)
        end
    end
end

--阳炎冲击
local function A292_Order(unit)
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A292_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A292')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "blizzard", targetLoc )
            return true
        end
        GroupClear(unitG)
    end 
    return false
end

--混沌陨石 
local function A293_Order(unit)
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A293_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A293')))
        then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 700, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "magicleash", targetLoc )
            return true
        end
        GroupClear(unitG)
    end
    return false
end

--熔炉精灵
local function A294_Order(unit)
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A294_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A294')))
    then
        IssueImmediateOrder( attacker, "autoentangle" )
        return true
    end
    return false
end

--急速冷却
local function A295_Order(unit)
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A295_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A295')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            OrderToUnit( attacker, "board", tarGetUnit )
            return true
        end
        GroupClear(unitG)
    end
    return false
end

--幽灵漫步
local function A296_Order(unit)
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A296_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A296')))
    then
        IssueImmediateOrder( attacker, "breathoffrost" )
        return true
    end
    return false
end

--寒冰之墙
local function A297_Order(unit)
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A297_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A297')))
    then
        IssueImmediateOrder( attacker, "autodispeloff" )
        return true
    end
    return false
end

--灵动迅捷
local function A298_Order(unit)
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A298_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A298')))
    then
        tarGetUnit = A298_tarDefunit[IsInTable(attacker, Tower_ALL)]
        if(nil == tarGetUnit or 0 >= GetUnitState(tarGetUnit, UNIT_STATE_LIFE)) then
            tarGetUnit = attacker
        end
        OrderToUnit( attacker, "carrionscarabsinstant" ,tarGetUnit)
        return true
    end
    return false
end

--强袭飓风
local function A299_Order(unit)
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A299_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A299')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "autodispelon", targetLoc )
            return true
        end
        GroupClear(unitG)
    end
    return false
end

--电磁脉冲
local function A300_Order(unit)
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A300_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A300')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "barkskinon", targetLoc )
            return true
        end
        GroupClear(unitG)
    end
    return false
end

--超震声波
local function A301_Order(unit)
    IssueImmediateOrder( unit, "roar" )
    IssueImmediateOrder( unit, "fanofknives" )
    IssueImmediateOrder( unit, "battleroar" )
    IssueImmediateOrder( unit, "howlofterror" )
end

local function A301_Use(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A301')))
    then
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            targetLoc = GetUnitLoc(tarGetUnit)
            OrderToLoc( attacker, "carrionscarabson", targetLoc )
            return true
        end
        GroupClear(unitG)
    end
    return false
end

--序列施法数据
local Kaer_Order_Array = {}
--序列施法进度
local Kaer_Order_Progress = {}
--每个技能切换函数
local Kaer_Func_Array = {A292_Order,A293_Order,A294_Order,A295_Order,A296_Order,A297_Order,A298_Order,A299_Order,A300_Order,A301_Order}
--每个技能释放函数
local Kaer_UseFunc_Array = {A292_Use,A293_Use,A294_Use,A295_Use,A296_Use,A297_Use,A298_Use,A299_Use,A300_Use,A301_Use}

--每个祈求者当前切出的技能
Kaer_Cur_Skill = {}

local function Kaer_Order_Progress_Update(index) 
    if nil == Kaer_Order_Array[index] or nil == Kaer_Order_Progress[index] then
        Kaer_Order_Array[index] = nil
        Kaer_Order_Progress[index] = nil
        return
    end

    Kaer_Order_Progress[index] = Kaer_Order_Progress[index] + 1
    if Kaer_Order_Progress[index] >= #Kaer_Order_Array[index] then
        Kaer_Order_Progress[index] = 0
    end
end

function H068_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    local index = GetUnitUserData(attacker) 
    if nil == Kaer_Cur_Skill[index] then
        Kaer_Cur_Skill[index] = {}
    end
    local kaerCurArr = Kaer_Cur_Skill[index]
    local kaerOrderStr = Kaer_Order_Array[index]
    --先判断该祈求者有无序列施法。
    if nil ~= kaerOrderStr then
        local curPro = Kaer_Order_Progress[index]
        local CurOrderNum = S2I(SubString(kaerOrderStr, curPro,curPro + 1 ))
        local orderIndex = CurOrderNum 
        if 0 == orderIndex then
            orderIndex = 10
        end
        if -1 == IsInTable(orderIndex, kaerCurArr) then
            if  Unit_Ability_Has_Cool_Down(attacker, GetId('A288')) then
                local funcOrder = Kaer_Func_Array[orderIndex]   
                funcOrder(attacker)
            end
            return
        end
        local funcUse = Kaer_UseFunc_Array[orderIndex]
        --如果成功施法了，那么更新序列信息
        if funcUse(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc) then
            Kaer_Order_Progress_Update(index)
        end
    --否则就是普通的快捷施法
    else
        local funcUse
        for i,v in pairs(kaerCurArr) do
            funcUse = Kaer_UseFunc_Array[v]
            if funcUse(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc) then
                break
            end 
        end
    end
    --阳炎冲击
    --混沌陨石
    --熔炉精灵
    --急速冷却
    --幽灵漫步
    --寒冰之墙
    --灵动迅捷
    --强袭飓风
    --电磁脉冲
    --超震声波
end
--玩家当前控制的单位，如果是祈求者或者它的皮肤，则输入的序列施法指令有效。
local PlayerCurUnit = {}

function PlayerChooseKaer(player,unit)
    local PlayerIndex = GetPlayerId(player) + 1
    PlayerCurUnit[PlayerIndex] = unit
    --这里可能还要加上序列施法的流光特效逻辑的。
end

local function IsSelfKaer(player,unit)
    if nil == unit then
        return false
    end
    if( player == GetOwningPlayer(unit) and false == IsUnitIllusion(unit) and (GetId("H068") == GetUnitTypeId(unit) or GetId("G102") == GetUnitTypeId(unit)) ) then
        return true
    end
    return false
end

local kaerIndexToName = {
    ["1"] = "<阳炎冲击>",
    ["2"] = "<混沌陨石>",
    ["3"] = "<熔炉精灵>",
    ["4"] = "<急速冷却>",
    ["5"] = "<幽灵漫步>",
    ["6"] = "<寒冰之墙>",
    ["7"] = "<灵动迅捷>",
    ["8"] = "<强袭飓风>",
    ['9'] = "<电磁脉冲>",
    ['0'] = '<超震声波>',
}
function Kaer_Ability_Order()
    local player = GetTriggerPlayer()
    local PlayerIndex = GetPlayerId(player) + 1
    local unit = PlayerCurUnit[PlayerIndex]
    if false == IsSelfKaer(player,unit) then
        DisplayTimedTextToPlayer(player, 0, 0, 5,SetTextColor("选中自己的祈求者之后输入序列施法指令才能生效。"))
        return
    end
    local orderStr = SubString(GetEventPlayerChatString(), 5,#GetEventPlayerChatString())
    local orderCode = S2I(orderStr)

    if(0 < orderCode)then
        local index = GetUnitUserData(unit)
        Kaer_Order_Progress[index] = 0
        Kaer_Order_Array[index] = orderStr
        local count = ""
        for i = 1, #orderStr, 1 do
            count = count..SetTextColor(kaerIndexToName[SubString(orderStr, i - 1,i)],2)
            if i == #orderStr then
                count = count .. "。"
            else
                count = count .. "-"
            end
        end
        DisplayTimedTextToPlayer(player, 0, 0, 13,SetTextColor("序列施法设置成功，您选中的祈求者会按顺序释放以下技能：")..count)
    else
        DisplayTimedTextToPlayer(player, 0, 0, 13,SetTextColor("输入的指令不符合规范，形如")..SetTextColor("-Kaer",2)..SetTextColor("135790",4)..SetTextColor("紫色部分即为序列施法将要执行的技能顺序"))
    end
end

function Kaer_Ability_Order_Close()
    local player = GetTriggerPlayer()
    local PlayerIndex = GetPlayerId(player) + 1
    local unit = PlayerCurUnit[PlayerIndex]
    if false == IsSelfKaer(player,unit) then
        DisplayTimedTextToPlayer(player, 0, 0, 5,SetTextColor("选中自己的祈求者之后才能取消序列施法。"))
        return
    end
    local index = GetUnitUserData(unit)
    Kaer_Order_Progress[index] = nil
    Kaer_Order_Array[index] = nil
    DisplayTimedTextToPlayer(player, 0, 0, 13,SetTextColor("该卡尔的序列施法已取消。"))
end
