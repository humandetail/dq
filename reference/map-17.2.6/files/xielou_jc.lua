--[=[
    泄露检测
        mod by 火凌之凤
               神奇海螺Raiden
        
    version : 1.22 
    date : 2021/4/16
	log:
		1.22 - 开关不再影响控制台开启关闭

    usage:
    	将此文件导入地图,修改路径为最外面 将下面代码中的test修改为在你地图里的文件名
    	新建触发器
    		事件 游戏逝去1秒 
    		动作 - 自定义代码
		        一般: 
		            call Cheat("exec-lua:test")
		        内置:
		            call AbilityId("exec-lua:test")
            
    	不懂啥是内置的就采用一般的方案
    
]=]


local wantPrintInGame = true

local dbg = require 'jass.debug'
local jass = require 'jass.common'
local con = require 'jass.console'
local print = con.write
local mt = {}
local handle_type = {
    ["+loc"] = "点",
    ["+EIP"] = "特效I",
    ["+EIm"] = "特效II",
    ["+EIf"] = "特效III",
    ["+tmr"] = "计时器",
    ["item"] = "物品",
    ["+w3u"] = "单位",
    ["+grp"] = "单位组",
    ["+dlb"] = "按钮",
    ["+dlg"] = "对话框",
    ["+w3d"] = "破坏物",
    ["+rev"] = "事件",
    ["alvt"] = "事件",
    ["bevt"] = "事件",
    ["devt"] = "事件",
    ["gevt"] = "事件",
    ["gfvt"] = "事件",
    ["pcvt"] = "事件",
    ["pevt"] = "事件",
    ["psvt"] = "事件",
    ["tmet"] = "事件",
    ["tmvt"] = "事件",
    ["uevt"] = "事件",
    ["wdvt"] = "事件",
    ["+flt"] = "Filter",
    ["+fgm"] = "可见度修正器",
    ["+frc"] = "玩家组",
    ["ghth"] = "哈希表",
    ["+mdb"] = "多面版",
    ["+ply"] = "玩家",
    ["+rct"] = "矩形区域",
    ["+agr"] = "不规则区域",
    ["+snd"] = "声音",
    ["+tid"] = "计时器窗口",
    ["+trg"] = "触发器",
    ["+tac"] = "触发器动作",
    ["tcnd"] = "触发条件",
    ["ipol"] = "物品池",
    ["+mbi"] = "多面板项目",
    ["gcch"] = "缓存"
}

local first_type_count = {}
local count = 0
function show_memory(playerID)
    print("1111111111111111111111111")
    local type_count = {}
    for i = 0x100001, 0x100000 + dbg.handlemax() do
        local type = dbg.handledef(i)
        if type then
            type = type.type
            if not type then
                type = "其他"
            end
            if handle_type[type] then
                type = handle_type[type]
            end
            type_count[type] = (type_count[type] or 0) + 1
        end
    end
    local content = ""
    local first_Value = ""
    for type, value in pairs(type_count) do
        first_Value = ""
        if nil ~= first_type_count[type] then
            first_Value = "（" .. first_type_count[type] .. "）"
        end
        content = content .. type .. ": " .. SetTextColor(value,1)  .. "    "
    end
    if 0 == count then
        first_type_count = type_count
    end
    count = count + 1
    if nil ~= playerID then
        print_player(playerID, "---------------------------------------", 10)
        print_player(playerID,("内存使用: %.3fmb"):format(collectgarbage("count") / 1024), 10)
        print_player(playerID, ("当前handle数量: %d, 最大handle数量: %d"):format(dbg.handlecount(), dbg.handlemax()), 10)
        print_player(playerID, content, 10)
        print_player(playerID, "---------------------------------------", 10)
    end
end

show_memory()
return mt