Damage_Panel_Arr = {}
local Timer_Update
local Allow_Flag


local function FormatData(num)
    local damageStr = ""
    local temp = 0
    damageStr = tostring(num)
    if(8 < #damageStr) then
        temp = num / 100000000
        damageStr = string.format("%.2f", temp)  .. "亿"
    elseif(4 < #damageStr) then
        temp = num / 10000
        damageStr = string.format("%.2f", temp) .. "万"
    end
    return damageStr
end

local function Update_Panel()
    table.sort( Damage_Panel_Arr, 
                function(a,b) 
                    if(nil == a) then 
                        return false
                    elseif(nil == b) then
                        return true
                    end
                    return a[2] > b[2] end )
    local unit
    local playerID
    local count = 0
    local damageSTR = ""
    local str
    for i = 0, 3, 1 do
        Jglobals.Dmg_UI_Count[i] = 0
        Jglobals.Dmg_Desc[i] = ""
        Jglobals.Dmg_Player[i] = ""
    end
    for i, tempArr in pairs(Damage_Panel_Arr) do
        unit = tempArr[1]
        if(nil == tempArr[1] or 0 >= GetUnitState(tempArr[1], UNIT_STATE_LIFE)) then
            Damage_Panel_Arr[i] = nil
        else
            damageSTR = FormatData(tempArr[2])
            playerID = tempArr[3]
            Jglobals.Dmg_UI_Count[count] = tempArr[2] / 100000
            --[[ if(8 < #tostring(tempArr[2])) then
                Jglobals.Dmg_UI_Count[count] = math.floor(tempArr[2] / 100000000)
            else
                Jglobals.Dmg_UI_Count[count] = tempArr[2]
            end ]]
            str = GetUnitName(tempArr[1])
            if(11 < #str) then
                str = string.sub(str,11)
            end
            Jglobals.Dmg_Desc[count] =  string.sub(str,1,string.find(str,"[%<%>]") - 1) .. "(Dps：" .. damageSTR .. ")"
            Jglobals.Dmg_Player[count] = GetPlayerNameStr(Player(playerID))
            count = count + 1
            if(3 < count) then
                break
            end
        end
    end
    SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 201)
end

function Damage_Panel_Destory()
    Damage_Panel_Reset()
    SetPlayerState(Player(11), PLAYER_STATE_RESOURCE_GOLD, 202)
end

function Damage_Panel_Start()
    Allow_Flag = true
    Timer_Update = CreateTimer()
    TimerStart(Timer_Update, 1, true, Update_Panel)
end

function Damage_Panel_Save(arr)
    if(false == Allow_Flag) then
        return
    end
    for i, tempArr in pairs(Damage_Panel_Arr) do
        if(tempArr[1] == arr[1] and tempArr[3] == arr[3]) then
            tempArr[2] = tempArr[2] + arr[2]
            return
        end
    end
    AddArrAny(Damage_Panel_Arr, arr)
end

function Damage_Panel_Reset()
    for i = 0, 3, 1 do
        Jglobals.Dmg_UI_Count[i] = 0
        Jglobals.Dmg_Desc[i] = ""
        Jglobals.Dmg_Player[i] = ""
    end
    Damage_Panel_Arr = {}
    Allow_Flag = false
    DestroyTimer(Timer_Update)
end
