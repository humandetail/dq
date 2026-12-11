
local A_Arr = {}
local Num_flag = {}
local Judge_Double = {}


local Buff_Arr = {
GetId('n230'), GetId('n233'), GetId('n236'), GetId('n239'),
GetId('n248'), GetId('g248'), GetId('n245'), GetId('n220'), 
GetId('n213'),GetId('n198'),GetId('n152')
}

local function Timer_Over_A(playerID)
    A_Arr[playerID] = 0
end

local function Eff_Show(Loc, size, playerID, effname)
    if nil ~= effname then
        CreateEffAtLoc(effname, Loc, 3, size)
    end
    delayTimeRunFunc(Timer_Over_A, 3,{playerID})
    A_Arr[playerID] = 1
end

local function Double_click(index)
    Judge_Double[index] = 0
end

function Somebody_chose(player,unit)
    if nil == player or nil == unit or not IsUnitOwnedByPlayer(unit, player) or IsUnitType(unit, UNIT_TYPE_STRUCTURE) or IsWorker(unit)then return end
    local playerID = GetPlayerId(player)
    local index = GetUnitUserData(unit)
    if 1 == Judge_Double[index] then
        if nil == Num_flag[playerID] then
            Num_flag[playerID] = 0
        end
        if 3 > Num_flag[playerID] then
            print_player(playerID, SetTextColor("输入 -Rang 开启/关闭攻击范围提示"))
            Num_flag[playerID] = Num_flag[playerID] + 1
        end

        if 1 == A_Arr[playerID] or 1 ~= Rang_Eff[playerID] then return end
        local Atk_Rang = GetUnitState(unit, ConvertUnitState(0x16))
        local Loc = GetUnitLoc(unit)
        local size = GetNumDecimal(Atk_Rang * 0.001, 2) * 10
        if -1 ~= IsInTable(GetUnitTypeId(unit), Buff_Arr) then
            if GetId('n248') == GetUnitTypeId(unit) or GetId('g248') == GetUnitTypeId(unit) then
                size = 5
            elseif GetId('n245') == GetUnitTypeId(unit) then
                size = 8
            elseif GetId('n220') == GetUnitTypeId(unit) then
                size = 5
            elseif GetId('n213') == GetUnitTypeId(unit) then
                size = 10
            elseif GetId('n198') == GetUnitTypeId(unit) then
                size = 5
            elseif GetId('n152') == GetUnitTypeId(unit) then
                size = 10
            end
            Eff_Show(Loc, size, playerID,"t_bossring_yellow.mdx")
        elseif IsUnitType(unit, UNIT_TYPE_HERO) or GetUnitTypeId(unit) == GetId('n208') and 0 < Atk_Rang then
            Eff_Show(Loc, size, playerID,"t_bossring_blue.mdx")
        end
        return
    end
    Judge_Double[index] = 1
    delayTimeRunFunc( Double_click, 0.5, {index})
end
