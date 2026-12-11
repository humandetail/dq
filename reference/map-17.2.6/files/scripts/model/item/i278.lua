i278_unit = {}
local Monser_arr = {}
function i278_Action(unit)
    if(-1 ~= IsInTable(unit, i278_unit)) then
        local player = GetOwningPlayer(unit)
        --UnitAddItem(unit, CreateItem(GetId('i278'), GetUnitX(unit), GetUnitY(unit)) )
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00该道具只能使用一次|r")
        return
    end
    AddArrAny(i278_unit, unit)
    local player = GetOwningPlayer(unit)
    DisplayTextToAll("|cffffcc00玩家|r" .. GetPlayerNameStr(player) .. "|cffffcc00使用了|r|cff00F5FF地精家族的护身符，|r|cffffcc00该玩家出怪口出生的怪物全部被清除！|r", 5)
    if(0 == GetPlayerId(player)) then
        Monser_arr = Mon_Mode1_0
    elseif(1 == GetPlayerId(player)) then
        Monser_arr = Mon_Mode1_1
    elseif(2 == GetPlayerId(player)) then
        Monser_arr = Mon_Mode1_2
    elseif(3 == GetPlayerId(player)) then
        Monser_arr = Mon_Mode1_3
    end
    for i,v in pairs(Monser_arr) do
        if (nil == v) then break end
        if( GetUnitTypeId(v) ~= GetId('mBOS') and
            GetUnitTypeId(v) ~= GetId('m999') and 
            GetUnitTypeId(v) ~= GetId('m998') and
            GetUnitState(v,UNIT_STATE_LIFE) > 0 and
            IsUnitOwnedByPlayer(v, Player(11)) and
            false == IsShopBoss(v) and
            -1 ~= IsInTable(v, Monser_arr)
        ) then
            KillUnit(v)          
        end
    end
    Monser_arr = {}
end

