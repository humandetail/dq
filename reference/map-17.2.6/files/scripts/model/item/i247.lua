
local japi = require "jass.japi"

local function CurCD(unit)
    local playerID = GetPlayerId(GetOwningPlayer(unit))
    if CheckPlayerHasShopItem(playerID, "BOXITEM018") then
        local cd = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, GetId("I247")), 1)
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId("I247")), 1, cd * 0.9)
    end
end

function I247_Action(unit,defUnit)
    local level = GetUnitLevel(defUnit)
    local gold = level * 300
    KillUnit(defUnit)
    SetPlayerState( GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD, GetPlayerState(GetOwningPlayer(unit), PLAYER_STATE_RESOURCE_GOLD) + gold)
    if(true == TxShow) then
        CreateEffAtLoc("Abilities\\Spells\\Other\\Transmute\\PileofGold.mdl", GetUnitLoc(defUnit), 1, 2)
    end
    delayTimeRunFunc(CurCD, 0.02, {unit})

    --刀圈夏季本 点兵成金
    Mall_ActivityTask_Update_Summer(GetOwningPlayer(unit),6,1)
    --刀圈冬季本 点金圣手
    Mall_ActivityTask_Update_Winter(GetOwningPlayer(unit),2,gold)
end