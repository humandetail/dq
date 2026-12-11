local N712_timer = {}
local N712_Light ={}

local function N712_End()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, N712_timer)
    local lighting = N712_Light[index]
    DestroyTimer(timer)
    if(nil ~= lighting) then
        DestroyLightning(lighting)
    end
    N712_timer[index] = nil
    N712_Light[index] = nil
end


function N712_Action(unit)
    local defUnit
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local N712_Life = GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.2
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1500, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        if( GetUnitTypeId(defUnit) ~= GetId('mBOS') and
            GetUnitTypeId(defUnit) ~= GetId('m999') and 
            GetUnitTypeId(defUnit) ~= GetId('m998') and
            GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and
            IsUnitOwnedByPlayer(defUnit, Player(11)) and
            false == IsShopBoss(defUnit)
        ) then
            -- DisplayTextToForce(GetPlayersAll(), "不朽尸王:  " .. N712_Life)
            -- DisplayTextToForce(GetPlayersAll(), "小怪:  " ..  GetUnitState(defUnit, UNIT_STATE_LIFE))
            N712_Life = N712_Life + GetUnitState(defUnit, UNIT_STATE_LIFE) * 0.5
            local timer = CreateTimer()
            TimerStart(timer, 0.5, false, N712_End)
            local lighting = AddLightningEx("SPLK", true, GetUnitX(unit), GetUnitY(unit), 100, GetUnitX(defUnit), GetUnitY(defUnit), 100)
            SetLightningColor( lightning, 0.32, 1.00, 0.60, 1.00 )
            local index = AddArrAny(N712_timer, timer)
            N712_Light[index] = lighting
        end
        GroupRemoveUnit(unitG, defUnit)
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_LIFE) + N712_Life)
    -- DisplayTextToForce(GetPlayersAll(), "N712_Life:  " .. N712_Life)
end