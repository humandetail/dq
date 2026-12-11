local N562_Unit = {}
local N562_Point = {}
local japi = require "jass.japi"
local function N562_Action_Handler()
    local temp
    for i,point in pairs(N562_Point) do
        CreateEffAtLoc("AZ_Kaer_T1.mdx", point, 1, 1)
        temp = CreateTempAndSetAbilityLv(Player(11), point, 0, 'T111', 1, 1 )
        IssueImmediateOrder( temp, "stomp" )
        RemoveLocation(point)
    end
    N562_Unit = {}
    N562_Point = {}
end

function N562_Action(skillUnit)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, 0, 0, 999999, null)

    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(UnitIsPlayer(unit) and 0 < GetUnitState(unit, UNIT_STATE_LIFE) and false == IsUnitHidden(unit) and 0 >= GetUnitAbilityLevel(unit, GetId('B111'))) then
            AddArrAny(N562_Unit, unit)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)

    local skillLv = GetUnitAbilityLevel(skillUnit, GetId('N562'))
    if(0 == skillLv) then
        return
    end
    local effSpd = 0.8 + (skillLv - 1) * 0.05
    local delayTime = 1.9 - skillLv * 0.06

    local point
    local unit_x
    local unit_y
    local temp_x
    local temp_y
    local eff
    for i,v in pairs(N562_Unit) do
        unit_x = GetUnitX(v)
        unit_y = GetUnitY(v)
        for j = 1, 3, 1 do
            temp_x = unit_x + GetRandomInt(1, 400) - 200
            temp_y = unit_y + GetRandomInt(1, 400) - 200
            point = Location(temp_x, temp_y)
            eff = CreateEffAtLoc("AZ_Kaer_T2.MDX", point, 1, 1)
            japi.EXSetEffectSpeed( eff, effSpd )
            AddArrAny(N562_Point, point)
        end
    end
    delayTimeRunFunc(N562_Action_Handler, delayTime)
end