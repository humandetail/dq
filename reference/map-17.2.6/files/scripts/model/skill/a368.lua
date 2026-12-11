local A368_timer = {}
local A368_Count = {}
local A368_defUnit = {}

local function A368_Arr(Arr,index)
    if(nil == Arr[index]) then
        local Brr = {}
        Arr[index] = Brr
    end
end


local function A368_End()
    local timer = GetExpiredTimer()
    local index = 0
    local count = 0
    for i, arr in pairs(A368_timer) do
        count = IsInTable(timer, arr)
        if(-1 ~= count) then
            index = i
            break
        end
    end

    DestroyTimer(timer)
    A368_Count[index][count] = nil
    A368_timer[index][count] = nil
    A368_defUnit[index][count] = nil
end

local japi = require 'jass.japi'

function A368_Damage(unit, defunit, damage)
    local index = GetUnitUserData(unit)
    local count = -1
    local Damage
    if (nil ~= A368_defUnit[index])  then 
         count = IsInTable(defunit, A368_defUnit[index])
    end
    if -1 ~= count and nil ~= A368_Count[index][count] then
        --油的层数h0
        local num = A368_Count[index][count]
        local addDamage = 1
        local MaxLifeDamage = 0
        local Int = GetHeroInt(unit,true) 
        if 5 >= num then
            damage = damage + num * Int * 0.5
            addDamage = 1 + num * 0.2
        else
            addDamage = 2
            damage = damage + Int * 2.5
            MaxLifeDamage = 0.02 * (num - 5) * GetUnitState(defunit, UNIT_STATE_LIFE)
        end
        Damage = damage * addDamage + MaxLifeDamage
        Damage = R2I(Damage)
        japi.EXSetEventDamage(Damage)
    end
end

function A368_Action(unit, skillTarLoc, skillID)

    local index = GetUnitUserData(unit)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local eff = "Objects\\Spawnmodels\\Undead\\UndeadBlood\\UndeadBloodGargoyle.mdl"
    local unitG = CreateGroup()
    local mon
    local count
    local timer
    local A368_skillLv = GetUnitAbilityLevel(unit, skillID)
    local A368_Max_Count = 5
    if 1 == A368_skillLv then
        A368_Max_Count = 5
    elseif 2 == A368_skillLv then
        A368_Max_Count = 6
    elseif 3 == A368_skillLv then
        A368_Max_Count = 7
    elseif 4 == A368_skillLv then
        A368_Max_Count = 8
    elseif 5 == A368_skillLv then
        A368_Max_Count = 9
    elseif 6 == A368_skillLv then
        A368_Max_Count = 10
    end
    -- 创建特效
    DestroyEffect(AddSpecialEffect(eff, loc_x, loc_y))
    DestroyEffect(AddSpecialEffect(eff, loc_x + 170, loc_y))
    DestroyEffect(AddSpecialEffect(eff, loc_x - 170, loc_y))
    DestroyEffect(AddSpecialEffect(eff, loc_x, loc_y + 170))
    DestroyEffect(AddSpecialEffect(eff, loc_x, loc_y - 170))
    DestroyEffect(AddSpecialEffect(eff, loc_x - 170, loc_y - 170))
    DestroyEffect(AddSpecialEffect(eff, loc_x - 170, loc_y + 170))
    DestroyEffect(AddSpecialEffect(eff, loc_x + 170, loc_y + 170))
    DestroyEffect(AddSpecialEffect(eff, loc_x + 170, loc_y - 170))

    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 375, null)
    for _ in _loop_() do
        --使用单元组的第一个
        mon = FirstOfGroup(unitG)
        --不满足条件就没了
        if (nil == mon) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then
            A368_Arr(A368_timer,index)
            A368_Arr(A368_Count,index)
            A368_Arr(A368_defUnit,index)
        
            --燃油叠加的层数
            if(-1 ~= IsInTable(mon,A368_defUnit[index]))then
                count = IsInTable(mon,A368_defUnit[index])
                A368_Count[index][count] = A368_Count[index][count]  + 1  
                if( A368_Max_Count < A368_Count[index][count]) then
                    A368_Count[index][count] = A368_Max_Count
                
                end
            else
                count = AddArrAny(A368_defUnit[index],mon)
                A368_Count[index][count] = 1
            end
        
            if(IsUnitType(GetFilterUnit(mon), UNIT_TYPE_HERO) == true and nil ~= unit and 0 < A368_Count[index][count] ) then
                CreateTextTagByUnit(A368_Count[index][count] .. "层燃油", 0.025, mon)
            end

            
            if(nil ~= A368_timer[index][count]) then
                DestroyTimer(A368_timer[index][count])
            end
            timer = CreateTimer()
            TimerStart(timer, 6, false, A368_End)
            A368_timer[index][count] = timer
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end

