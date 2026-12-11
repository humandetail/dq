
local function A291_RemoveEff(unit)
    UnitRemoveAbility( unit, GetId("T516"))
    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(100))
end

function A291_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A291'))
    --因为删除光环要3秒时间所以写了7秒实际是10秒  这里我还是写9秒吧
    UnitAddAbility(unit,GetId("T516"))
    UnitMakeAbilityPermanent( unit, true, GetId("T516") )
    SetUnitAbilityLevel(unit, GetId("T516"),level)
    delayTimeRunFunc(A291_RemoveEff,11,{unit})

    SetUnitVertexColor(unit, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
end