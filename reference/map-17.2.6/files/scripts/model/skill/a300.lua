local A300_timer = {}
local A300_temp = {}
local A300_frequency = {}
local A300_unit = {}

local function A300_damage(temp,unit,index)
    CreateEffAtLoc("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", GetUnitLoc(temp), 1, 3) 
    local defUnit
    local damage
    local magic
    local mana
    local thunderLv = GetUnitAbilityLevel(unit, GetId('A286'))
    local needMana = thunderLv * 200 + 500
    local getMana = 0
    local locX = GetUnitX(temp)
    local locY = GetUnitY(temp)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, GetUnitX(temp), GetUnitY(temp), 675, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            magic = GetUnitState(defUnit, UNIT_STATE_MANA) - needMana
            mana = needMana
            if(0 > magic)then
                magic = 0
                mana = GetUnitState(defUnit, UNIT_STATE_MANA)
            end
            SetUnitState( defUnit, UNIT_STATE_MANA, magic )
            getMana = mana + getMana
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    local damage = GetUnitState(unit, UNIT_STATE_MANA) * (0.25 * thunderLv + 0.5)
    SetRealDamagePoint( unit,0,675,locX,locY,damage )
    SetUnitState( unit, UNIT_STATE_MANA, GetUnitState(unit, UNIT_STATE_MANA) + getMana * 0.5 )
end

local function A300_Stop_It(index)
    local timer = A300_timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    local temp = A300_temp[index]
    local unit = A300_unit[index]
    A300_damage(temp,unit,index)
    if(nil ~= temp)then
        UnitApplyTimedLife(temp, GetId("BHwe"), 0.1)
    end
    A300_unit[index] = nil
    A300_timer[index] = nil
    A300_temp[index] = nil
    A300_frequency[index] = nil
end

local function A300_start()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A300_timer)
    local unit = A300_unit[index]
    A300_frequency[index] = A300_frequency[index] + 1
    if(A300_frequency[index] > 20) then
        A300_Stop_It(index)
        return
    end
    local temp = A300_temp[index]
    SetUnitScale(temp, A300_frequency[index]*0.15+1, A300_frequency[index]*0.15+1, A300_frequency[index]*0.15+1)
end

function A300_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local timer = A300_timer[index]
    if(nil ~= timer) then
        A300_Stop_It(index)
    end
    local tempname = 'q083'
    if(GetUnitTypeId(unit) == GetId('G102')) then
        tempname = 'q092'
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetLocationX(skillTarLoc),GetLocationY(skillTarLoc), 0)
    local number = 0
    timer = CreateTimer()
    TimerStart(timer, 0.1, true, A300_start)
    A300_timer[index] = timer
    A300_temp[index] = temp
    A300_frequency[index] = number
    A300_unit[index] = unit
end