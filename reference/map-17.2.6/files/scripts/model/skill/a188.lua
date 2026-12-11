local A188_defUnit = {}
function A188_Action(unit,skillID)
    local point = GetUnitLoc(unit)
    --牵引范围为500+力量值的0.5
    local range = 500
    if(Has_A_Item(unit)) then
        local HeroStr = GetHeroStr(unit, true)
        range = range + math.floor(HeroStr * 0.5)
        if(1400 < range) then
            range = 1400
        end
    end
    local defUnit
    local Max_Dis = 1500
    local Min_DisdefUnit 

    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    --Max_Dis只是一个比1000大的距离
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then 
            local Distance = GetDistance(unit,defUnit)
            AddArrAny(A188_defUnit, defUnit)
            if(Max_Dis > Distance) then
                Max_Dis = Distance
                Min_DisdefUnit = defUnit
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    for i,v in pairs(A188_defUnit) do
        local randomPos = Location(GetUnitX(Min_DisdefUnit) + GetRandomInt(10, 50), GetUnitY(Min_DisdefUnit) + GetRandomInt(10, 50))
        A186_End_A188(v)
        SetUnitPositionLoc(v, randomPos)
    end
    point = GetUnitLoc(Min_DisdefUnit)
    local level = GetUnitAbilityLevel(unit, skillID)
    local tempName = "T199"
    if(GetUnitTypeId(unit) == GetId('G085')) then
        tempName = "T421"
        CreateEffAtLoc("Hero_Magnataur_N1S_V_Target_1.mdx", point, 0.1, 1)
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, level, 1 )
    SetUnitUserData(temp, GetUnitUserData(unit))
    IssueImmediateOrder( temp, "stomp" )
    A188_defUnit = {}
end
  