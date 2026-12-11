
--死亡缠绕

local A394_timer = {}
local A394_unit = {}
local A394_TarUnitArr = {}
local A394_Damage = {}
local A394_number = {}

local function A394_Dmg()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A394_timer)
    if -1 == index then 
        DestroyTimer(timer)
        return
    end
    local unit = A394_unit[index]
    local TarUnitArr = A394_TarUnitArr[index]
    local damage = A394_Damage[index]
    local num = A394_number[index]
    if 5 < num then
        A394_End(index)
        return
    end
    if not TarUnitArr or 0 >= GetArrRealLen(TarUnitArr) then
        A394_End(index)
        return
    end

    A394_number[index] = num + 1

    for _, tarUnit in pairs(TarUnitArr) do
        SetPhyDamage(unit, tarUnit, damage)
    end
end

function A394_Action(unit, skillTarLoc)
    local level = GetUnitAbilityLevel(unit, GetId('A394'))
    if 0 >= level then return end
    if TxShow then
        CreateEffAtLoc("rumiawarstompcaster.mdx", skillTarLoc, 0.5, 2)
    end

    local timer = CreateTimer()
    local index = AddArrAny(A394_timer, timer)
    A394_unit[index] = unit
    A394_TarUnitArr[index] = GetLocRange(skillTarLoc, 600, 2)
    A394_Damage[index] = 1000 + level * 500 + (3 + level * 2) * GetHeroStr(unit, true)
    A394_number[index] = 0
    TimerStart(timer, 0.5, true, A394_Dmg)

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, "T719", 1, 1)
    SetUnitUserData(temp, GetUnitUserData(unit))
    for _, tarUnit in pairs(A394_TarUnitArr[index]) do
        IssueTargetOrder(temp, "thunderbolt", tarUnit)
    end
end

function A394_End(index)
    DestroyTimer(A394_timer[index])
    A394_timer[index] = nil
    A394_unit[index] = nil
    A394_TarUnitArr[index] = nil
    A394_Damage[index] = nil
    A394_number[index] = nil
end