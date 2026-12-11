A318_Tar_DefUnit = {}
local A318_Timers = {}

local function A318_Timers_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A318_Timers)
    local unit = Tower_ALL[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    for i = 1, 18, 1 do
        UnitRemoveAbility( unit, GetId("T"..(i+522)))
        UnitRemoveAbility( unit, GetId("T"..(i+547)))
    end
    A318_Timers[index] = nil
end

function A318_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    local defindex = GetUnitUserData(defUnit)
    local timer = A318_Timers[defindex]
    if(nil ~= timer)then
        DestroyTimer(timer)
        for i = 1, 18, 1 do
            UnitRemoveAbility( defUnit, GetId("T"..(i+522)))
            UnitRemoveAbility( defUnit, GetId("T"..(i+547)))
        end
        A318_Timers[defindex] = nil
    end
    A318_Tar_DefUnit[index] = defUnit
    local unitID = GetUnitTypeId(defUnit)
    local attribute = Get_UnitData_By_ID(unitID, "Primary")
    local level = GetUnitAbilityLevel(unit, GetId('A318'))
    if(GetUnitTypeId(unit) == GetId('G114'))then
        level = GetUnitAbilityLevel(unit, GetId('A330'))
    end
    if(Has_A_Item(unit))then
        if "STR" == attribute then
            UnitAddAbility( defUnit, GetId("T"..(level+522)) )
            UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+522)) )
        elseif "AGI" == attribute then
            UnitAddAbility( defUnit, GetId("T"..(level+528)) )
            UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+528)) )
        elseif "INT" == attribute then
            UnitAddAbility( defUnit, GetId("T"..(level+534)) )
            UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+534)) )
        end
    else
        if "STR" == attribute then
            UnitAddAbility( defUnit, GetId("T"..(level+547)) )
            UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+547)) )
        elseif "AGI" == attribute then
            UnitAddAbility( defUnit, GetId("T"..(level+553)) )
            UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+553)) )
        elseif "INT" == attribute then
            UnitAddAbility( defUnit, GetId("T"..(level+559)) )
            UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+559)) )
        end
    end
    local time = level + 9
    timer = CreateTimer()
    TimerStart(timer, time, true, A318_Timers_end)
    A318_Timers[defindex] = timer
end