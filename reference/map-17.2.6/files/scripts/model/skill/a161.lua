local A161_Unit = {}
local A161_timer = {}
local A161_Light ={}
local function A161_End()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A161_timer)
    local lighting = A161_Light[index]
    DestroyTimer(timer)
    if(nil ~= lighting) then
        DestroyLightning(lighting)
    end
    A161_timer[index] = nil
    A161_Light[index] = nil
end


local function GetTarGetUnit(unit, angle, defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 300, null)
    local distance = GetDistance(unit, defUnit)
    local tempUnit
    local tarUnit
    for _ in _loop_() do
        tempUnit = FirstOfGroup(unitG)
        if (nil == tempUnit) then
            break
        end
        if(0 < GetUnitState(tempUnit, UNIT_STATE_LIFE)) then
            if(distance < GetDistance(unit, tempUnit)) then
                if(15 > math.abs(angle - AngleBetweenPoints(GetUnitLoc(unit), GetUnitLoc(tempUnit)))) then
                    tarUnit = tempUnit
                    break
                end
            end
        end
        GroupRemoveUnit(unitG, tempUnit)
    end
    if(nil ~= tarUnit) then
        AddArrAny(A161_Unit, tarUnit)
        GetTarGetUnit(unit, angle, tarUnit)
    end
    -- DisplayTextToAll("" .. #A161_Unit, 2)
    GroupClear(unitG)
    DestroyGroup(unitG) 
end

function A161_Action(unit, defUnit)
    local index = GetUnitUserData(unit)
    AddArrAny(A161_Unit, defUnit)
    local angle = AngleBetweenPoints(GetUnitLoc(unit), GetUnitLoc(defUnit))
    GetTarGetUnit(unit, angle, defUnit)
    local temp
    local tempName = 'T173'
    if(GetUnitTypeId(unit) == GetId('G072')) then
        tempName = 'T261'
    end
    for i, v in pairs(A161_Unit) do
        temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(v), 0, tempName, 1, 1 )
        SetUnitUserData(temp, index)  
        IssueTargetOrder( temp, "thunderbolt", v )
        if(true == TxShow and GetUnitTypeId(unit) == GetId('G072')) then
            CreateEffByUnit("H118.mdx", v, "head", 2.2)
        end
        if(nil ~= A161_Unit[i+1])then
            local timer = CreateTimer()
            TimerStart(timer, 2, false, A161_End)
            local lighting = AddLightningEx("MFPB", true, GetUnitX(v), GetUnitY(v), 100, GetUnitX(A161_Unit[i+1]), GetUnitY(A161_Unit[i+1]), 100)
            -- SetLightningColor( lightning, 1, 0.7, 0, 0.8 )
            local index = AddArrAny(A161_timer, timer)
            A161_Light[index] = lighting
        end
    end
    A161_Unit = {}
end