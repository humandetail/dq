local A133_timer = {}
local A133_value = {}
local A133_Defunit ={}

A133_tarDefunit = {}
function A133_Action(unit,defUnit)
    --加入军团默认选择，这个数组就随着军团拆掉清空了，影响不大
    A133_tarDefunit[IsInTable(unit, Tower_ALL)] = defUnit
    local index = IsInTable(defUnit, A133_Defunit)
    if(index == -1) then
        index = AddArrAny(A133_Defunit,defUnit)
    end
    local skillLv = GetUnitAbilityLevel(unit, GetId('A133'))
    --移除负面的buff
    UnitRemoveBuffs( defUnit, false, true )
    local timer = A133_timer[index]
    --新加的强攻是否比之前的弱
    if(GetUnitAbilityLevel(defUnit, GetId('T155')) > skillLv ) then
        return
    end 
    DestroyTimer(timer)
    if(true == TxShow) then
        CreateEffByUnit("Abilities\\Spells\\Human\\InnerFire\\InnerFireTarget.mdl", defUnit, "head", 7)
    end
    timer = CreateTimer()
    TimerStart(timer, 7, false, A133_Over)
    A133_timer[index] = timer

    UnitRemoveAbility( defUnit, GetId("T155"))
    UnitAddAbility(defUnit,GetId("T155"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T155") )
    SetUnitAbilityLevel(defUnit, GetId("T155"),skillLv)
    UnitRemoveAbility( defUnit, GetId("T156"))
    UnitAddAbility(defUnit,GetId("T156"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T156") )
    SetUnitAbilityLevel(defUnit, GetId("T156"),skillLv) 
end

function A133_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A133_timer)
    local defUnit = A133_Defunit[index]
    DestroyTimer(timer)
    UnitRemoveAbility( defUnit, GetId("T155"))
    UnitRemoveAbility( defUnit, GetId("T156"))
    A133_timer[index] = nil
    A133_Defunit[index] = nil
end