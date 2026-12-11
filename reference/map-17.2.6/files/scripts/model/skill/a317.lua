A317_Tar_DefUnit = {}
local A317_Timers = {}

local function A317_Timers_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A317_Timers)
    local unit = Tower_ALL[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    for i = 1, 6, 1 do
        UnitRemoveAbility( unit, GetId("T"..(i+516)))
    end
    A317_Timers[index] = nil
end

function A317_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    A317_Tar_DefUnit[index] = defUnit
    local Str = GetHeroStr(unit, true)
    local level = GetUnitAbilityLevel(unit, GetId('A317'))
    local damage = (Str * level + 100) * 2
    SetRealDamagePoint( unit,0.7,500,GetUnitX(defUnit),GetUnitY(defUnit),damage )
    
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G114'))then
        CreateEffByUnit("Hero_OmniscientKnight_N4S_R_Target_1.mdx", defUnit, "chest", 0.1, 1)
        CreateEffByUnit("Hero_OmniscientKnight_N4S_R_Target_2.mdx", defUnit, "chest", 0.1, 1)
    elseif(true == TxShow and GetUnitTypeId(unit) == GetId('H072'))then
        CreateEffByUnit("Abilities\\Spells\\Undead\\FrostArmor\\FrostArmorTarget.mdl", defUnit, "chest", 0.1, 1)
        CreateEffByUnit("Abilities\\Spells\\Human\\Resurrect\\ResurrectTarget.mdl", defUnit, "chest", 0.1, 1)
    end

    UnitAddAbility( defUnit, GetId("T"..(level+516)) )
    UnitMakeAbilityPermanent( defUnit, true, GetId("T"..(level+516)) )

    local defindex = GetUnitUserData(defUnit)
    local timer = A317_Timers[defindex]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 10, true, A317_Timers_end)
    A317_Timers[defindex] = timer
end