local A258_timer = {}
local A258_angle1 = {}
local A258_angle2 = {}
local A258_angle3 = {}
local A258_angle4 = {}
local A258_spacing1 = {}
local A258_spacing2 = {}
local A258_spacing3 = {}
local A258_spacing4 = {}
local A258_temp1 = {}
local A258_temp2 = {}
local A258_temp3 = {}
local A258_temp4 = {}
local A258_frequency = {}
local A258_skillTarLoc = {}
local A258_unit = {}

local function A258_Stop_It(index)
    local timer = A258_timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    --召唤的小凤凰到位置了，删除掉
    if(nil ~= A258_temp1[index])then
        RemoveUnit(A258_temp1[index])
    end
    if(nil ~= A258_temp2[index])then
        RemoveUnit(A258_temp2[index])
    end
    if(nil ~= A258_temp3[index])then
        RemoveUnit(A258_temp3[index])
    end
    if(nil ~= A258_temp4[index])then
        RemoveUnit(A258_temp4[index])
    end
    --给个伤害
    local unit = A258_unit[index]
    local point = A258_skillTarLoc[index]
    local damage = GetUnitState(unit, UNIT_STATE_MAX_LIFE) * GetUnitAbilityLevel(unit, GetId('A258')) * 0.1
    SetMagicDamagePoint( unit,0,500,GetLocationX(point),GetLocationY(point),damage )
    if(GetUnitTypeId(unit) == GetId('G089')) then
        CreateEffAtLoc("firaga_2pf.mdx", point, 1, 3)
    else
        CreateEffAtLoc("firaga_2.mdx", point, 1, 3)
    end
    SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_LIFE) + GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.2)

    A258_timer[index] = nil
    A258_angle1[index] = nil
    A258_angle2[index] = nil
    A258_angle3[index] = nil
    A258_angle4[index] = nil
    A258_spacing1[index] = nil
    A258_spacing2[index] = nil
    A258_spacing3[index] = nil
    A258_spacing4[index] = nil
    A258_temp1[index] = nil
    A258_temp2[index] = nil
    A258_temp3[index] = nil
    A258_temp4[index] = nil
    A258_frequency[index] = nil
    A258_skillTarLoc[index] = nil
    A258_unit[index] = nil
end

local function A258_Set_Out()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A258_timer)
    A258_frequency[index] = A258_frequency[index] + 1
    if(A258_frequency[index] > 20) then
        A258_Stop_It(index)
        return
    end
    --召唤的小凤凰移动位置
    SetUnitX(A258_temp1[index],GetUnitX(A258_temp1[index]) + A258_spacing1[index] * Cos(math.rad(A258_angle1[index])))
    SetUnitY(A258_temp1[index],GetUnitY(A258_temp1[index]) + A258_spacing1[index] * Sin(math.rad(A258_angle1[index])))
    SetUnitX(A258_temp2[index],GetUnitX(A258_temp2[index]) + A258_spacing2[index] * Cos(math.rad(A258_angle2[index])))
    SetUnitY(A258_temp2[index],GetUnitY(A258_temp2[index]) + A258_spacing2[index] * Sin(math.rad(A258_angle2[index])))
    SetUnitX(A258_temp3[index],GetUnitX(A258_temp3[index]) + A258_spacing3[index] * Cos(math.rad(A258_angle3[index])))
    SetUnitY(A258_temp3[index],GetUnitY(A258_temp3[index]) + A258_spacing3[index] * Sin(math.rad(A258_angle3[index])))
    SetUnitX(A258_temp4[index],GetUnitX(A258_temp4[index]) + A258_spacing4[index] * Cos(math.rad(A258_angle4[index])))
    SetUnitY(A258_temp4[index],GetUnitY(A258_temp4[index]) + A258_spacing4[index] * Sin(math.rad(A258_angle4[index])))
end

function A258_Action(unit,skillTarLoc)
    if(GetUnitState(unit, UNIT_STATE_LIFE) < GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.11)then
        DisplayTimedTextToPlayer(GetOwningPlayer(unit), 0, 0, 5, "|cffffcc00您的生命值不足10%。|r" )
        return
    end
    SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_LIFE) - GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.10)
    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    --召唤的小凤凰到技能释放点的角度
    local angle1 = AngleBetweenPoints(Location(loc_x + 200,loc_y + 200),skillTarLoc)
    local angle2 = AngleBetweenPoints(Location(loc_x + 200,loc_y - 200),skillTarLoc)
    local angle3 = AngleBetweenPoints(Location(loc_x - 200,loc_y + 200),skillTarLoc)
    local angle4 = AngleBetweenPoints(Location(loc_x - 200,loc_y - 200),skillTarLoc)
    --召唤的小凤凰
    local tempname = 'q076'
    if(GetUnitTypeId(unit) == GetId('G089')) then
        tempname = 'q077'
    end
    local temp1 = CreateUnit( GetOwningPlayer(unit), GetId(tempname), loc_x + 200, loc_y + 200, angle1)
    local temp2 = CreateUnit( GetOwningPlayer(unit), GetId(tempname), loc_x + 200, loc_y - 200, angle2)
    local temp3 = CreateUnit( GetOwningPlayer(unit), GetId(tempname), loc_x - 200, loc_y + 200, angle3)
    local temp4 = CreateUnit( GetOwningPlayer(unit), GetId(tempname), loc_x - 200, loc_y - 200, angle4)
    --召唤的小凤凰到技能释放点的距离的0.05倍
    local spacing1 = DistanceBetweenPoints(Location(loc_x + 200,loc_y + 200),skillTarLoc) * 0.05
    local spacing2 = DistanceBetweenPoints(Location(loc_x + 200,loc_y - 200),skillTarLoc) * 0.05
    local spacing3 = DistanceBetweenPoints(Location(loc_x - 200,loc_y + 200),skillTarLoc) * 0.05
    local spacing4 = DistanceBetweenPoints(Location(loc_x - 200,loc_y - 200),skillTarLoc) * 0.05

    local timer = A258_timer[index]
    if(nil ~= timer)then
        A258_Stop_It(index)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.03, true, A258_Set_Out)
    A258_timer[index] = timer
    A258_angle1[index] = angle1
    A258_angle2[index] = angle2
    A258_angle3[index] = angle3
    A258_angle4[index] = angle4
    A258_spacing1[index] = spacing1
    A258_spacing2[index] = spacing2
    A258_spacing3[index] = spacing3
    A258_spacing4[index] = spacing4
    A258_temp1[index] = temp1
    A258_temp2[index] = temp2
    A258_temp3[index] = temp3
    A258_temp4[index] = temp4
    A258_frequency[index] = 0
    A258_skillTarLoc[index] = skillTarLoc
    A258_unit[index] = unit
end

