local A328_Timer = {}
local A328_Point = {}
local A328_Number = {}
local A328_Damage = {}

local function A328_Skill_Point(point,unit,damage)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    local defUnit
    local distance
    local angle
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            --暂停单位
            PauseUnit( defUnit, true )
            --移动单位到黑洞里，到了就不移动
            distance = DistanceBetweenPoints(GetUnitLoc(defUnit),point)
            angle = AngleBetweenPoints(GetUnitLoc(defUnit),point)
            if(5 <= distance)then
                SetUnitPositionLoc(defUnit,PolarProjectionBJ(GetUnitLoc(defUnit), 10, angle))
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    SetMagicDamagePoint( unit,0,500,loc_x,loc_y,damage )
end

local function A328_End_Eff(point)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    local defUnit
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            --暂停单位
            PauseUnit( defUnit, false )
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
end

local function A328_timer_End(index)
    local timer = A328_Timer[index]
    DestroyTimer(timer)
    A328_Timer[index] = nil
    A328_Point[index] = nil
    A328_Number[index] = nil
    A328_Damage[index] = nil
end

local function A328_Skill_Loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A328_Timer)
    local unit = Tower_ALL[index]
    local point = A328_Point[index]
    A328_Number[index] = A328_Number[index] + 1
    if(nil == unit or 30 < A328_Number[index]) then
        A328_End_Eff(point)
        A328_timer_End(index)
        return
    end
    A328_Skill_Point(point, unit,A328_Damage[index])
end

function A328_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    if(GetUnitTypeId(unit) == GetId('G275')) then
     --特效马甲
     local temp1 = CreateUnit( GetOwningPlayer(unit), GetId("q203"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
     UnitApplyTimedLife(temp1, GetId("BHwe"), 3)
    else
     --特效马甲
     local temp1 = CreateUnit( GetOwningPlayer(unit), GetId("q103"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
     local temp2 = CreateUnit( GetOwningPlayer(unit), GetId("q104"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
     local temp3 = CreateUnit( GetOwningPlayer(unit), GetId("q104"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
     local temp4 = CreateUnit( GetOwningPlayer(unit), GetId("q104"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
     local temp5 = CreateUnit( GetOwningPlayer(unit), GetId("q104"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
     UnitApplyTimedLife(temp1, GetId("BHwe"), 3)
     UnitApplyTimedLife(temp2, GetId("BHwe"), 3)
     UnitApplyTimedLife(temp3, GetId("BHwe"), 3)
     UnitApplyTimedLife(temp4, GetId("BHwe"), 3)
     UnitApplyTimedLife(temp5, GetId("BHwe"), 3)
    end
    --技能马甲
    local temp = CreateUnit( GetOwningPlayer(unit), GetId("q105"), GetLocationX(skillTarLoc), GetLocationY(skillTarLoc), 0)
    SetUnitUserData(temp, index)
    UnitAddAbility( temp, GetId("T547") )
    UnitMakeAbilityPermanent( temp, true, GetId("T547") )
    OrderToLoc( temp, "cloudoffog", skillTarLoc )

    if(Has_A_Item(unit)) then
        A327_Action(unit,skillTarLoc)
    end

    UnitApplyTimedLife(temp, GetId("BHwe"), 3)
    
    local timer = A328_Timer[index]
    if(nil ~= timer) then
        A328_timer_End(index)
    end
    local number = 0
    timer = CreateTimer()
    TimerStart(timer, 0.1, true, A328_Skill_Loop)
    A328_Timer[index] = timer
    A328_Point[index] = skillTarLoc
    A328_Number[index] = number

    local damage = GetUnitAbilityLevel(unit, GetId('A328')) * (GetHeroInt(unit, true) + 200) * 0.1
    A328_Damage[index] = damage
end