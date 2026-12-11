local mRuneList = {"i718", "i719", "i720", "i721", "i722", "i723"}
local mItemList = {}
local timer = nil
function RuneRefresh()
    local randomNum = GetRandomInt(1, 100)
    if (50 > randomNum and 0 == Game_Mode) then
        timer = CreateTimer()
        TimerStart(timer, 15, false, CreateRune)
    end
end

function CreateRune()
    DestroyTimer(timer)
    if (0 < GetArrRealLen(mItemList)) then
        return
    end
    --创建神符
    local arr = {}
    for i, v in pairs(Player_Index_Arr) do
        arr[#arr + 1] = v
    end
    local loc_x = GetLocationX(point_runes[arr[GetRandomInt(1, #arr)]]) + 10
    local loc_y = GetLocationY(point_runes[arr[GetRandomInt(1, #arr)]]) - 220
    local point = Location(loc_x,loc_y)


    local randomNum = mRuneList[GetRandomInt(1, #mRuneList)]
    local item = CreateItemLoc(GetId(randomNum), point)
    AddArrAny(mItemList, item)
end


function ClearRune()
    mItemList = {}
end