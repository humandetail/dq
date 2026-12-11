local A082_Number = {}
local A082_Timer = {}
local A082_Temp = {}
local A082_SkillTarLoc = {}
local A082_Def_Unit = {}

local japi = require "jass.japi"
function A082_Action(unit,skillTarLoc)
    local index = IsInTable(unit, Tower_ALL)
    A082_Def_Unit[index] = {}
    local point =  GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local distance = DistanceBetweenPoints(point,skillTarLoc)
    local loc_x = GetUnitX(unit) - (1800 - distance) * Cos(math.rad(angle))
    local loc_y = GetUnitY(unit) - (1800 - distance) * Sin(math.rad(angle))
    local point1 = Location(loc_x,loc_y)
    local tempName = "T079"
    local modelScale = 2
    if(GetUnitTypeId(unit) == GetId('G042')) then
        tempName = 'T080'
        CreateEffAtLoc("AZ_Coco_T2_Gather.mdx", skillTarLoc, 2, 1)
        modelScale = 1.2
    end
    if(GetUnitTypeId(unit) == GetId('G090')) then
        tempName = 'T430'
        CreateEffAtLoc("AZ_CocoChristmas_T1_Gather.mdx", skillTarLoc, 1, 1)
        modelScale = 1
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point1, 0, tempName, GetUnitAbilityLevel(unit, GetId('A082')), 10,"q022")
    SetUnitScale(temp,modelScale,modelScale,modelScale )
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
    if(Has_A_Item(unit)) then
        local timer = A082_Timer[index]
        if(nil ~= timer) then
            DestroyTimer(timer)
        end
        timer = CreateTimer()
        TimerStart(timer, 2, true, A082_Time_Over)
        A082_SkillTarLoc[index] = skillTarLoc
        A082_Number[index] = 2
        A082_Temp[index] = temp
        A082_Timer[index] = timer
    end
    --local eff = CreateEffAtLoc("AZ_Monkeykingbattle_Q.MDX",point, 0.5,1)
end

local A082_Buff_Unit = {}
local A082_Buff_Timer = {}

local function Buff_Timer_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A082_Buff_Timer)
    DestroyTimer(timer)
    if -1 == index then
        return
    end
    local unit = A082_Buff_Unit[index]
    if nil ~= unit then
        UnitRemoveAbility(unit, GetId("T222"))
    end
    A082_Buff_Timer[index] = nil
    A082_Buff_Unit[index] = nil
end

function A082_Damage(attacker, defUnit)
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T081', 1, 1 )
    SetUnitUserData(temp, IsInTable(attacker, Tower_ALL)) 
    IssueTargetOrder( temp, "thunderbolt", defUnit )
    local def_Units = A082_Def_Unit[IsInTable(attacker, Tower_ALL)]
    if -1 ~= IsInTable(defUnit, def_Units) then
        return
    end
    AddArrAny(def_Units, defUnit)
    if 0 >= GetUnitAbilityLevel(attacker, GetId('T222')) then
        UnitAddAbility(attacker, GetId("T222"))
        SetUnitAbilityLevel(attacker, GetId('T222'), 1)
        return
    end
    local level = GetUnitAbilityLevel(attacker, GetId('T222'))
    if 15 <= level then
        return
    end
    SetUnitAbilityLevel(attacker, GetId('T222'), level + 1)
    local index = IsInTable(attacker, A082_Buff_Unit)
    if -1 == index then
        index = AddArrAny(A082_Buff_Unit, attacker)
    end
    local timer = A082_Buff_Timer[index]
    if nil ~= timer then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 5, false, Buff_Timer_Over)
    A082_Buff_Timer[index] = timer
end

function A082_Time_Over( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A082_Timer)
    IssuePointOrderLoc( A082_Temp[index], "carrionswarm", A082_SkillTarLoc[index] )
    A082_Number[index] = A082_Number[index] - 1
    if(A082_Number[index] <= 0)then
        DestroyTimer(timer)
        A082_SkillTarLoc[index] = nil
        A082_Number[index] = nil
        A082_Temp[index] = nil
        A082_Timer[index] = nil
        A082_unit[index] = nil

        A082_Temp1[index] = nil
        A082_Temp2[index] = nil
        A082_point1[index] = nil
        A082_point2[index] = nil
    end
end