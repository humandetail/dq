
--幽冥剧毒
local A398_timer = {}
local A398_unit = {}
local A398_loc = {}
local A398_number = {}

function A398_Dmg(index)
    if not index then
        local timer = GetExpiredTimer()
        index = IsInTable(timer, A398_timer)
    end
    if -1 == index then 
        DestroyTimer(timer)
        return
    end
    if 5 < A398_number[index] then
        A398_End(index)
        return
    end
    local unit = A398_unit[index]
    local level = GetUnitAbilityLevel(unit, GetId('A398'))
    if 0 >= level then
        A398_End(index)
        return
    end
    A398_number[index] = A398_number[index] + 1
    local skillTarLoc = A398_loc[index]
    local emenyArr = GetLocRange(skillTarLoc, 600, 2)
    local damage = (GetHeroAgi(unit, false) + 500) * (level + 1)
    for _, value in pairs(emenyArr) do
        SetRealDamage(unit, value, damage)
    end
end

function A398_Action(unit, skillTarLoc)
    local level = GetUnitAbilityLevel(unit, GetId('A398'))
    if 0 >= level then return end

    local timer = CreateTimer()
    local index = AddArrAny(A398_timer, timer)
    A398_unit[index] = unit
    A398_loc[index] = skillTarLoc
    A398_number[index] = 0
    TimerStart(timer, 1, true, A398_Dmg)
    A398_Dmg(index)
    if TxShow then
        CreateEffAtLoc("A398.mdx", skillTarLoc, 4, 2)
    end
end

function A398_End(index)
    DestroyTimer(A398_timer[index])
    A398_timer[index] = nil
    A398_unit[index] = nil
    A398_loc[index] = nil
    A398_number[index] = nil
end