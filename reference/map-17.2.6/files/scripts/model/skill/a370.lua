
local loc_x
local loc_y
local maJia
local lifetime = 15
local A370_timer = {}
local A370_feijiArr = {}
local A370_Num = {}

local A370_distance = 800

local function A370_Add_MaJia(distance, angle, skillTarLoc, index, unit)
    loc_x = GetLocationX(skillTarLoc) + distance * Cos(math.rad(angle))
    loc_y = GetLocationY(skillTarLoc) + distance * Sin(math.rad(angle))
    --GetOwningPlayer(unit)

    for j = 1, 3, 1 do
        maJia = CreateUnit(GetOwningPlayer(unit), GetId('q118'),loc_x,loc_y, angle)
        UnitApplyTimedLife(maJia, GetId("BHwe"), lifetime)
    end
end

local function A370_After(unit,skill)
    local index = GetUnitUserData(unit)
    local loc = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), loc, 0, skill, 1, 15,"q200" )
    SetUnitUserData(temp, index)
    for j = 1, 9, 1 do
        A370_Add_MaJia(A370_distance, 40*j, loc, index, unit)
    end
end

local function A370_loop_end(index)
    if nil ~= A370_timer[index] then
        DestroyTimer(A370_timer[index])
    end
    A370_timer[index] = nil
    if nil ~= A370_feijiArr[index] then
        for i,v in pairs(A370_feijiArr[index])do
            if 0 ~= GetUnitTypeId(v) then
                RemoveUnit(v)
            end
        end

    end
    
    A370_feijiArr[index] = nil
    A370_Num[index] = nil
    A370_timer[index] = nil
end

local function A370_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A370_timer)
    local unit = Tower_ALL[index]
    local mj_1 = A370_feijiArr[index][1]
    local mj_2 = A370_feijiArr[index][2]
    A370_Num[index] = A370_Num[index] + 1 
    local angle = 3 * A370_Num[index]
    local loc_x = GetLocationX(GetUnitLoc(unit)) + A370_distance * Cos(math.rad(angle))
    local loc_y = GetLocationY(GetUnitLoc(unit)) + A370_distance * Sin(math.rad(angle))

    SetUnitPositionLocFacingBJ(mj_1, Location(loc_x, loc_y), angle + 90)

     loc_x = GetLocationX(GetUnitLoc(unit)) + A370_distance * Cos(math.rad(-angle))
     loc_y = GetLocationY(GetUnitLoc(unit)) + A370_distance * Sin(math.rad(-angle))
     SetUnitPositionLocFacingBJ(mj_2, Location(loc_x, loc_y), -angle - 90)

    if 55 <= A370_Num[index] then
        CreateEffAtLoc("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", Location(loc_x, loc_y), 0.5, 1)
        
        A370_loop_end(index)
    end
end


function A370_Action(unit, skillID)
    local index = GetUnitUserData(unit)
    local skillLv = GetUnitAbilityLevel(unit, skillID)
    if(1 == skillLv)then
        skill = 'T342'
    elseif(2 == skillLv)then
        skill = 'T343'
    elseif(3 == skillLv)then
        skill = 'T344'
    elseif(4 == skillLv)then
        skill = 'T345'
    elseif(5 == skillLv)then
        skill = 'T346'
    elseif(6 == skillLv)then
        skill = 'T350'
    end
    local loc = GetUnitLoc(unit)
    local loc_x = GetLocationX(loc) + A370_distance * Cos(math.rad(0))
    local loc_y = GetLocationY(loc) + A370_distance * Sin(math.rad(0))
    local maJia_1 = CreateUnit(GetOwningPlayer(unit), GetId('q119'),loc_x,loc_y,  90)
    local maJia_2 = CreateUnit(GetOwningPlayer(unit), GetId('q119'),loc_x,loc_y, - 90)
    CreateEffByUnit("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", maJia_1, "origin", 2)
    CreateEffByUnit("Environment\\LargeBuildingFire\\LargeBuildingFire1.mdl", maJia_2, "origin", 2)
    local timer = CreateTimer()
    A370_timer[index] = timer
    TimerStart(timer, 0.018, true, A370_loop)
    A370_feijiArr[index] = {}
    A370_feijiArr[index][1] = maJia_1
    A370_feijiArr[index][2] = maJia_2
    A370_Num[index] = 0
    delayTimeRunFunc( A370_After, 0.9, {Tower_ALL[index],skill})
end