local A247_Timer = {}
local A247_number = {}
local A247_group = {}
local A247_Own = {}

local function A247_Arr(Arr,index)
    if(nil == Arr[index]) then
        local Brr = {}
        Arr[index] = Brr
    end
end

local function A247_Skill_Loop_End(index,Vestindex)
    local timer = GetExpiredTimer()
    DestroyTimer(timer)
    local temp = A247_group[index][Vestindex]
    UnitApplyTimedLife(temp, GetId("BHwe"), 0.01)
    A247_Timer[index][Vestindex] = nil
    A247_Own[index][Vestindex] = nil
    A247_group[index][Vestindex] = nil
    A247_number[index][Vestindex] = nil
end

local function A247_Skill_Loop()
    local timer = GetExpiredTimer()
    local index = 0
    local Vestindex = 0
    for i,v in pairs(A247_Timer) do
        Vestindex = IsInTable(timer, A247_Timer[i])
        if(-1 ~= Vestindex) then
            index = i
            break
        end
    end
    local temp = A247_group[index][Vestindex]
    local point = GetUnitLoc(temp)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point) 
    local damage = 0
    local unit = A247_Own[index][Vestindex]
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G088')) then
        CreateEffAtLoc("Hero_STormSpirit_N2S_E_Source.mdx", point, 1, 1)
    else
        CreateEffAtLoc("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", point, 1,0.8)
    end
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    local defunit
    local A247_Flag = false
    for _ in _loop_() do
        defunit = FirstOfGroup(unitG)
        if (nil == defunit) then break end
        GroupRemoveUnit(unitG, defunit)
        if (0 < GetUnitState(defunit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defunit, Player(11))) then
            if(true == TxShow and GetUnitTypeId(unit) == GetId('G088')) then
                CreateEffByUnit("Hero_STormSpirit_N2S_R_Target_Point.mdx", defunit, "origin", 1,1)
            else
                CreateEffByUnit("Abilities\\Weapons\\Bolt\\BoltImpact.mdl", defunit, "origin", 1,1)
            end
            A247_Flag = true
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    if A247_Flag then
        local level = GetUnitAbilityLevel(unit, GetId('A247'))
        local HeroInt = GetHeroInt(unit, true)
        local HeroMana = GetUnitState(unit, UNIT_STATE_MAX_MANA)
        if(1 == level)then
            damage = HeroInt * 1 + 100
        elseif(2 == level)then
            damage = HeroInt * 3 + 200
        elseif(3 == level)then
            damage = HeroInt * 5 + 300
        elseif(4 == level)then
            damage = HeroInt * 7 + 400
        elseif(5 == level)then
            damage = HeroInt * 9 + 500
        elseif(6 == level)then
            damage = HeroInt * 9 + 0.1*HeroMana + 600
        end
        damage = R2I(damage)
        SetMagicDamagePoint( unit,0,500,loc_x,loc_y,damage )
        A247_Skill_Loop_End(index,Vestindex)
        return
    end
    A247_number[index][Vestindex] = A247_number[index][Vestindex] + 1
    if(60 <= A247_number[index][Vestindex])then
        A247_Skill_Loop_End(index,Vestindex)
    end
end

function A247_Action(unit)
    local index = GetUnitUserData(unit)
    local number = 0
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local point = GetUnitLoc(unit)
    local angle = GetUnitFacing(unit)
    local tempname = "q070"
    if(GetUnitTypeId(unit) == GetId('G088')) then
        tempname = "q073"
    end
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), loc_x, loc_y, angle)
    SetUnitVertexColor(temp, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    UnitApplyTimedLife(temp, GetId("BHwe"), 12)
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G088')) then
        CreateEffAtLoc("Hero_STormSpirit_N2S_E_Source.mdx", point, 1, 1)
        CreateEffAtLoc("Hero_STormSpirit_N2S_R_Start_1.mdx", point, 1, 1)
        CreateEffAtLoc("Hero_STormSpirit_N2S_R_Start_3.mdx", point, 1, 1)
    else
        CreateEffAtLoc("Abilities\\Spells\\Human\\ManaFlare\\ManaFlareBoltImpact.mdl", point, 1,0.8)
        CreateEffAtLoc("Abilities\\Spells\\Orc\\LightningShield\\LightningShieldTarget.mdl", point, 1, 1)
    end
    A247_Arr(A247_Timer,index)
    A247_Arr(A247_number,index)
    A247_Arr(A247_group,index)
    A247_Arr(A247_Own,index)
    local Vestindex = IsInTable(temp,A247_group[index])
    if(-1 == Vestindex)then
        Vestindex = AddArrAny(A247_group[index],temp)
    end
    
    local timer = A247_Timer[index][Vestindex]
    if(nil ~= timer) then
        A247_Skill_Loop_End(index,Vestindex)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.2, true, A247_Skill_Loop)
    A247_Timer[index][Vestindex] = timer
    A247_number[index][Vestindex] = number
    A247_Own[index][Vestindex] = unit
end