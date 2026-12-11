A381_tarDefunit = {}


local function A381_end(defUnit, data)
    if nil ~= defUnit and 0 < data then
        SetUnitState(defUnit, ConvertUnitState(0x13), GetUnitState(defUnit, ConvertUnitState(0x13)) - data)
    end
end

function A381_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A381'))
    A381_tarDefunit[index] = defUnit
    local data =  100 * level

    SetUnitState(defUnit, ConvertUnitState(0x13), GetUnitState(defUnit, ConvertUnitState(0x13)) + data)
    delayTimeRunFunc(A381_end, 7,{defUnit, data})
    --自然之力长树
    A380_Action(unit,defUnit)
end

--[[ local loc = GetUnitLoc(defUnit)
local position = PolarProjectionBJ(loc, 200.0, 100 )
--local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'Aloc', 1, 20,"q143" )
RemoveUnit(temp)
DestroyTimer(timer)
temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T060', 1, 7,"q143" ) ]]