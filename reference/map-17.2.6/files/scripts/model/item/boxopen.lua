local japi = require "jass.japi"
function BoxOpen_Action(boxID, BOX_Drop_Arr )
    local unit = GetManipulatingUnit()
    local box_num_arr = {}
    local num_sum = 0
    for i, v in pairs(BOX_Drop_Arr) do
        box_num_arr[#box_num_arr + 1] = v[1]
        num_sum = num_sum + v[1]
    end
    local flag_num = GetRandomInt(1, num_sum)
    local index = 0
    for i, v in pairs(box_num_arr) do
        if(flag_num <= v) then
            index = i
            break
        end
        flag_num = flag_num - v
    end
    local itemIDArr = BOX_Drop_Arr[index]
    local itemID = itemIDArr[GetRandomInt(2, #itemIDArr)]
    UnitAddItem( unit, CreateItem(GetId(itemID), GetUnitX(unit), GetUnitY(unit)) )
    local content = "|cffffcc00玩家|r" .. GetPlayerNameStr(GetOwningPlayer(unit)) .. "|cffffcc00打开|r" .. 
                    japi.EXGetItemDataString(GetId(boxID), 4) .. "|cffffcc00开出了|r" .. 
                    japi.EXGetItemDataString(GetId(itemID), 4) .. "|cffffcc00！|r"
    DisplayTextToAll(content, 5)
end