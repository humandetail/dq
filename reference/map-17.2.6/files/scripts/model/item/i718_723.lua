--选取所有玩家做动作
local function ForAllPlayer(call)
    for i, v in pairs(Player_Index_Arr) do
        call(v)
    end
end

--选取所有玩家的所有单位做动作
local function ForAllPlayerAllUnit(call, condition)
    for i, v in pairs(Player_Index_Arr) do
        local unitG = GetUnitsOfPlayerMatching(Player(v), Condition(condition))
        local unit = nil
        for _ in _loop_() do
            unit = FirstOfGroup(unitG)
            if (nil == unit) then
                break
            end
            call(unit)
            GroupRemoveUnit(unitG, unit)
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
    end
end

--赏金
function i718_723_Action01(unit, useItem)
    ClearRune()
    local unit = GetTriggerUnit()
    local addMoney = 88
    if(0 < cur_monLv) then
        addMoney = cur_monLv * 166
    end
    local content = ""
    local scale = 1
    SetPlayerState( Player(0), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(0), PLAYER_STATE_RESOURCE_GOLD) + addMoney)
    SetPlayerState( Player(1), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(1), PLAYER_STATE_RESOURCE_GOLD) + addMoney)
    SetPlayerState( Player(2), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(2), PLAYER_STATE_RESOURCE_GOLD) + addMoney)
    SetPlayerState( Player(3), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(Player(3), PLAYER_STATE_RESOURCE_GOLD) + addMoney)
    CreateEffAtLoc("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", GetUnitLoc(unit), 1, scale)
    DisplayTextToAll("|cffffcc00赏金神符被捡起所有玩家获得" .. addMoney .. "金币。 ", 4)
end

--力量
function i718_723_Action02(unit, useItem)
    ClearRune()
    DisplayTextToAll("|cffffcc00力量神符被捡起所有英雄物理伤害+20%，持续10秒。", 4)
end

--奥术
function i718_723_Action03(unit, useItem)
    ClearRune()
    DisplayTextToAll("|cffffcc00奥数神符被捡起所有英雄法术伤害+20%，持续10秒。", 4)
end

--极速
function i718_723_Action04(unit, useItem)
    ClearRune()
    ForAllPlayerAllUnit(
        function(u)
            --创建马甲
            local maJia = CreateUnit(GetOwningPlayer(u), GetId("q001"), GetUnitX(u), GetUnitY(u), GetUnitFacing(u))
            UnitAddAbility(maJia, GetId("I224"))
            --马甲施放嗜血术
            IssueTargetOrder(maJia, "bloodlust", u)
            --水元素生命周期
            UnitApplyTimedLife(maJia, "BHwe", 3)
        end,
        function()
            return GetFilterUnit() ~= unit
        end
    )
    DisplayTextToAll("|cffffcc00急速神符被捡起所有英雄攻击速度+50%，持续10秒。", 4)
end


--幻象
function i718_723_Action05(unit, useItem)
    ClearRune()
    ForAllPlayerAllUnit(
        function(u)
            --创建马甲
            local maJia = CreateUnit(GetOwningPlayer(u), GetId("q001"), GetUnitX(u), GetUnitY(u), GetUnitFacing(u))
            UnitAddAbility(maJia, GetId("I225"))
            --马甲施放幻象权杖
            IssueTargetOrderById(maJia, 852274, u)
            --水元素生命周期
            UnitApplyTimedLife(maJia, "BHwe", 3)
        end,
        function()
            return IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO) == true
        end
    )
    DisplayTextToAll("|cffffcc00幻想神符被捡起所有英雄获得一个幻象，持续10秒。", 4)
end

--恢复
function i718_723_Action06(unit, useItem)
    ClearRune()
    ForAllPlayerAllUnit(
        function(u)
            --所有英雄回50%蓝
            local mana = GetUnitState(u, UNIT_STATE_MANA)
            local manaMax = GetUnitState(u, UNIT_STATE_MAX_MANA)
            SetUnitState(u, UNIT_STATE_MANA, mana + manaMax / 2)
            DestroyEffect(AddSpecialEffect("Abilities\\Spells\\Items\\AIma\\AImaTarget.mdl", GetUnitX(u), GetUnitY(u)))
        end,
        function()
            return GetFilterUnit() ~= unit and IsUnitType(GetFilterUnit(), UNIT_TYPE_HERO)
        end
    )
    DisplayTextToAll("|cffffcc00恢复神符被捡起所有英雄恢复50%最大魔法值。", 4)
end

