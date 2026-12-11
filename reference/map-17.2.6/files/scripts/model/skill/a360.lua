local A360_UnitArr = {}
local A360_TimerArr = {}
local A360_atk = {}

local function A360_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A360_TimerArr)
    if nil ~= A360_TimerArr[index] then
        DestroyTimer(A360_TimerArr[index])
    end
    SetUnitVertexColor(A360_UnitArr[index], 50, 50, 50, 255)
    SetUnitState(A360_UnitArr[index], ConvertUnitState(0x13), GetUnitState(A360_UnitArr[index], ConvertUnitState(0x13)) - A360_atk[index])


    A360_atk[index] = nil
    A360_UnitArr[index] = nil
    A360_TimerArr[index] = nil
end


--[[ local function A360_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A360_TimerArr)
    A360_NumArr[index] = A360_NumArr[index] + 1
    if 50 <= A360_NumArr[index] then
        A360_end(index)
        return
    end
    if nil ~= A360_UnitArr[index] then
        UnitRemoveBuffs(A360_UnitArr[index], false, true )
    end
T580
end ]]
--[[ function A360_Atk(attacker, defUnit)
    local level = GetUnitAbilityLevel(attacker, GetId('A360'))
    local atk = GetUnitState(attacker, ConvertUnitState(0x12)) + GetUnitState(attacker, ConvertUnitState(0x13))
    local damage = math.ceil(atk * (level * 0.2 + 0.8))
    SetPhyDamage( attacker, defUnit, damage )
end
 ]]
function A360_Action(unit, skillID)
    local index = GetUnitUserData(unit)
    if nil ~= A360_TimerArr[index] then
        DestroyTimer(A360_TimerArr[index])
        SetUnitVertexColor(A360_UnitArr[index], 50, 50, 50, 255)
        SetUnitState(A360_UnitArr[index], ConvertUnitState(0x13), GetUnitState(A360_UnitArr[index], ConvertUnitState(0x13)) - A360_atk[index])
        A360_atk[index] = nil
        A360_UnitArr[index] = nil
        A360_TimerArr[index] = nil
    end
    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, skillID)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T580', level, 1 )
    SetUnitUserData(temp, index)  
    IssueTargetOrder( temp, "bloodlust", unit )
    A360_atk[index] = 400 + level * 100
    SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + A360_atk[index])

    SetUnitVertexColor(unit, 23, 23, 23, 255)
    local timer = CreateTimer()
    TimerStart(timer, 8, false, A360_end)
    A360_UnitArr[index] = unit
    A360_TimerArr[index] = timer
end

