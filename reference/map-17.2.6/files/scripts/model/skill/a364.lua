
local flag_Arr = {}
local timerArr = {}
local damageArr = {}

local function A364_clean(index)
    if nil ~= timerArr[index] then
        DestroyTimer(timerArr[index])
    end
    timerArr[index] = nil
    flag_Arr[index] = nil
    damageArr[index] = nil
end

local function A364_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, timerArr)
    A364_clean(index)
end


function A364_Action(unit, skillID)
    local index = GetUnitUserData(unit)
    if 1 == flag_Arr[index] then
        A364_clean(index)
    end
    if nil == flag_Arr[index] then
        flag_Arr[index] = 1
    end
    local level = GetUnitAbilityLevel(unit, skillID)
    local damage = level * 200 + 300
    damageArr[index] = damage
    CreateEffAtLoc("icywind.mdl", GetUnitLoc(unit), 3, 1)
    local timer = CreateTimer()
    TimerStart(timer, 5, false, A364_end)
    timerArr[index] = timer
end

function A364_Atk(realAtker, defUnit)
    local index = GetUnitUserData(realAtker)
    if 1 ~= flag_Arr[index] then
        return
    end

    local damage = damageArr[index]
    if nil ~= damage and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE) then
        SetMagicDamage( realAtker, defUnit, damage )
        CreateTextTagByUnit("|cff5CACEE"..math.floor(damage).."!|r", 0.03, defUnit)
    end
end

function A364_Study(skillUnit, skillType)

    UnitRemoveAbility( skillUnit, GetId('A365'))
    UnitRemoveAbility( skillUnit, GetId('A366'))

    UnitAddAbility( skillUnit, GetId('A365') )
    UnitMakeAbilityPermanent( skillUnit, true, GetId("A365") )
    UnitAddAbility( skillUnit, GetId('A366') )
    UnitMakeAbilityPermanent( skillUnit, true, GetId("A366") )

    local skillLv = GetUnitAbilityLevel(skillUnit, skillType)   
    SetUnitAbilityLevel(skillUnit, GetId('A365'),skillLv)
    SetUnitAbilityLevel(skillUnit, GetId('A366'),skillLv)
 
end
--Has_A_Item(unit)