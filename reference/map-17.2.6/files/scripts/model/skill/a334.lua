local A334_Number = {}
local A334_Timers = {}
local A334_defUnit = {}

local function A334_Arr(Arr,index)
    if(nil == Arr[index]) then
        local Brr = {}
        Arr[index] = Brr
    end
end

local function A334_Damage(unit,defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local level = GetUnitAbilityLevel(unit, GetId('A334'))
    if(GetUnitTypeId(unit) == GetId('G330') or GetUnitTypeId(unit) == GetId('G329')) then
        level = GetUnitAbilityLevel(unit, GetId('A357'))
    end
    local HeroAgi = GetHeroAgi(unit, true)
    local damage = (HeroAgi * 2 + 100) * level * 0.1
    SetMagicDamagePoint(unit,0,400,loc_x,loc_y,damage)
end

local function A334_Skill_Loop_End(index,Vestindex)
    local timer = A334_Timers[index][Vestindex]
    DestroyTimer(timer)
    A334_Number[index][Vestindex] = nil
    A334_Timers[index][Vestindex] = nil
    A334_defUnit[index][Vestindex] = nil
end

local function A334_Skill_Loop()
    local timer = GetExpiredTimer()
    local index = 0
    local Vestindex = 0
    for i,v in pairs(A334_Timers) do
        Vestindex = IsInTable(timer, v)
        if(-1 ~= Vestindex) then
            index = i
            break
        end
    end
    local unit = Tower_ALL[index]
    local defUnit = A334_defUnit[index][Vestindex]
    A334_Damage(unit,defUnit)
    A334_Number[index][Vestindex] = A334_Number[index][Vestindex] + 1
    if (50 < A334_Number[index][Vestindex]) then 
        A334_Skill_Loop_End(index,Vestindex)
    end
end

function A334_Action(unit,defUnit)
    local index = GetUnitUserData(unit)
    A334_Arr(A334_Timers,index)
    A334_Arr(A334_defUnit,index)
    A334_Arr(A334_Number,index)
 --[[    local Vestindex = IsInTable(number,A334_Number[index])
    if(-1 == Vestindex)then
        Vestindex = AddArrAny(A334_Number[index],number)
    end ]]
    local timer = CreateTimer()
--[[     if(nil ~= timer) then
        A334_Skill_Loop_End(index,Vestindex)
    end ]]
    TimerStart(timer, 0.1, true, A334_Skill_Loop)
    local Vestindex = AddArrAny(A334_Timers[index],timer)
    A334_Number[index][Vestindex] = 0
    A334_defUnit[index][Vestindex] = defUnit
    local EffID = "flux3.mdx"
    if(GetUnitTypeId(unit) == GetId('G329') or GetUnitTypeId(unit) == GetId('G330')) then
        EffID = "T2414.mdx"
    end
    if(true == TxShow) then
        CreateEffByUnit(EffID, defUnit, "origin",5)
    end
end