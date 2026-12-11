local A111_Light = {}
A111_timers = {}
A111_113_tar = {}
A111_113_A = {}

--闪电之链结束
function A111_end(index)
    local unit = Tower_ALL[index]
    local lighting = A111_Light[index]
    local defUnit = A111_113_tar[index]
    local timer = A111_timers[index]
    --判断摧毁被连接单位

    if(nil ~= defUnit and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE))then
        if( nil == HasItem(defUnit, GetId(A_ITEM_ID))) then
            Drop_A_Item(defUnit)
        end
        SetUnitState(defUnit, ConvertUnitState(0x25),GetUnitState(defUnit, ConvertUnitState(0x25)) + 0.1 )
    end
    A112_end(index)
    -- DisplayTextToForce(GetPlayersAll(),  GetUnitState(defUnit, ConvertUnitState(0x25)))
    DestroyTimer(timer)
    DestroyLightning(lighting)
    A111_Light[index] = nil
    A111_timers[index] = nil
    A111_113_tar[index] = nil
    A111_113_A[index] = nil
end

--进入设置闪电之链效果函数
function A111_timer_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A111_timers)
    local lighting = A111_Light[index]
    local unit = Tower_ALL[index]
    local defUnit = A111_113_tar[index]
    --摧毁被连接单位
    if(nil == defUnit or 0 >= GetUnitState(defUnit, UNIT_STATE_LIFE))then
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00被连接单位被摧毁。|r" )
        A111_end(index)
    else
        --设置闪电之链
        MoveLightningEx(lighting, true, GetUnitX(unit), GetUnitY(unit), 90, GetUnitX(defUnit), GetUnitY(defUnit), 90)
        -- DisplayTextToForce(GetPlayersAll(),  GetUnitState(defUnit, ConvertUnitState(0x25)))
        --小精灵A杖效果
        if( nil == HasItem(defUnit, GetId(A_ITEM_ID))) then
            if (Has_A_Item(unit) and nil == A111_113_A[index]) then
                A111_113_A[index] = defUnit
                Use_A_Item(defUnit)
            elseif (false == Has_A_Item(unit) and nil ~= A111_113_A[index]) then
                A111_113_A[index] = nil
                Drop_A_Item(defUnit)
            end
        end

        --更新过载
        A112_timer_loop(index)

        --距离过大断开连接
        local duanKaiJuli = 1000
        if GetUnitTypeId(defUnit) == GetId('H046') or GetUnitTypeId(defUnit) == GetId('G065') then
            duanKaiJuli = 2000
        end
        if duanKaiJuli < GetDistance(unit, defUnit ) then
            DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00距离过大断开连接。|r" )
            A111_end(index)
        end
    end
end

--闪电之链主函数
function A111_Action(unit, defUnit)
    local player = GetOwningPlayer(unit)
    local defPlayer = GetOwningPlayer(defUnit)
    if(player ~= defPlayer)
    then
        if(Help_Arr[GetConvertedPlayerId(defPlayer)] == 1)
        then
            DisplayTextToPlayer(player, 0, 0, "|cffffffff您的队友拒绝了您的精灵羁绊技能，输入-Help可以解锁帮助|r")
            DisplayTextToPlayer(defPlayer, 0, 0, "|cffffffff您拒绝了队友的精灵羁绊技能，输入-Help可以解锁帮助|r")
            return
        else
            DisplayTextToPlayer(defPlayer, 0, 0, "|cffffffff队友的小精灵对你的英雄使用了羁绊技能，输入-Help可以禁止帮助|r")
        end
    end
    --多个小精灵不能连接同一个单位
    if (-1 == IsInTable(defUnit, A111_113_tar)) then
        local index = IsInTable(unit, Tower_ALL)
        --判断小精灵是否已链接一个单位  Tower_ALL
        if(nil ~= A111_113_tar[index])then
            A111_end(index)
        end 
        
        local lightingType
        if(GetUnitTypeId(unit) == GetId('G057')) then
            lightingType = "JIEYG"
        elseif(GetUnitTypeId(unit) == GetId('G058')) then
            lightingType = "JIEY"
        else
            lightingType = "CLPB"
        end
        local lighting = AddLightningEx(lightingType, true, GetUnitX(unit), GetUnitY(unit), 90, GetUnitX(defUnit), GetUnitY(defUnit), 90)
        local timer
        timer = A111_timers[index]
        if(timer ~= nil) then
            DestroyTimer(timer)
        end
        timer = CreateTimer()
        --减少攻击间隔
        SetUnitState(defUnit, ConvertUnitState(0x25), GetUnitState(defUnit, ConvertUnitState(0x25)) - 0.1 )
        TimerStart(timer, 1, true, A111_timer_loop)
        A111_timers[index] = timer
        A111_113_tar[index] = defUnit
        A111_Light[index] = lighting
    else
        DisplayTimedTextToPlayer( GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00多个小精灵无法链接同一个英雄单位。|r" )
    end
end
