local A270_UnitArr = {}
local A270_TimerUp = {}
local A270_Number = {}
local A270_Atk = {}
local A270_Hero = {}

local A270_Str = {
    "海象神拳",
    "蚊虫叮咬",
    "海象神拳",
    "下辈子见",
    "海象神拳",
    "一拳上天",
    "海象神拳",
    "超级加倍",
    "海象神拳",
    "海象神拳"
}
local unit_flage = {}

local function time_rate()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A270_TimerUp)
    local unitArray = A270_UnitArr[index]
    local speed = 20
    local unit = A270_Hero[index]
    local defunit
    local temp
    local loc
    local damage = A270_Atk[index] * (GetUnitAbilityLevel(unit, GetId('A270')) * 4 + 16 ) * 0.5
    A270_Number[index] = A270_Number[index] + 1
    if (A270_Number[index] >= 41 and A270_Number[index] < 80) then
        speed = -speed
    elseif(A270_Number[index] == 80) then
        for i = 1, #unitArray, 1 do 
            defunit = unitArray[i]
            if (0 < GetUnitState(defunit, UNIT_STATE_LIFE)) then
                PauseUnit( defunit, false )
                UnitRemoveAbility( defunit, GetId("T212"))
                SetUnitFlyHeight( defunit, GetUnitDefaultFlyHeight(defunit), 0.00 )
                temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T434', 1, 2)
                SetUnitUserData(temp, index)
                IssueTargetOrder(temp, "slow", defunit)
            end
        end
        loc = GetUnitLoc(defunit)
        SetPhyDamagePoint( unit, 0, 300, GetLocationX(loc), GetLocationY(loc), damage )
        DestroyTimer(timer)
        A270_TimerUp[index] = nil
        A270_Number[index] = nil
        A270_UnitArr[index] = nil
        A270_Atk[index] = nil
        A270_Hero[index] = nil
        return
    end
    for j = 1, #unitArray, 1 do 
        unit = unitArray[j]
        if (0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            SetUnitFlyHeight( unit, GetUnitFlyHeight(unit) + speed, 0 )
        end
    end
end

function A270_Attack(unit,defUnit)
   -- UnitRemoveAbility(unit, GetId('B224'))
    UnitRemoveAbility(unit, GetId('T433'))
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitArray = {}
    local skinmodel = 1
    if(GetUnitTypeId(unit) == GetId('G094')) then
        CreateEffByUnit("AZ_YmirChristmas_R.mdx",unit, "origin",1,2)
        skinmodel = 2
    else
        local eff = CreateTextTagLocBJ( A270_Str[GetRandomInt(1, 10)], GetUnitLoc(unit), 50.00, 15, 100, 0, 0, 0 )
        SetTextTagVisibility( eff, true )
        SetTextTagPermanent( eff, false )
        SetTextTagVelocityBJ( eff, 64, 90 )
        SetTextTagLifespan( eff, 3 )
        SetTextTagFadepoint( eff, 2 )
    end

    PauseUnit( defUnit, true )
    UnitAddAbility(defUnit,GetId("T212"))
    UnitAddAbility(defUnit,GetId('Arav'))
    UnitRemoveAbility(defUnit,GetId('Arav'))
    if(2 == skinmodel) then
        CreateEffByUnit("Hero_DemonWitch_N1S_R_Source.mdx", defUnit,"origin", 2, 2)
    else
        CreateEffByUnit("Abilities\\Spells\\Undead\\FreezingBreath\\FreezingBreathMissile.mdl", defUnit,"origin", 1, 1)
    end
    AddArrAny(unitArray,defUnit)
    if(0 < #unitArray) then
        local timer = CreateTimer()
        TimerStart(timer, 0.02, true, time_rate)
        local index = AddArrAny(A270_TimerUp, timer)
        A270_TimerUp[index] = timer
        A270_Atk[index] = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
        A270_Number[index] = 0
        A270_UnitArr[index] = unitArray
        A270_Hero[index] = unit
    end
    --end
end

local function A270_Cd(index)
    unit_flage[index] = nil
end

local function A270_AddSkill(unit)
    local index = GetUnitUserData(unit)

    if nil ~= unit_flage[index] then
        return
    end

    local skillLv = GetUnitAbilityLevel(unit, GetId('A270'))
    UnitAddAbility(unit,GetId("T433"))
    UnitMakeAbilityPermanent( unit, true, GetId("T433") )
    SetUnitAbilityLevel(unit, GetId("T433"), skillLv)
    unit_flage[index] = 1
    delayTimeRunFunc(A270_Cd, 0.6, {index})
end

function A270_Action(unit)
    A270_AddSkill(unit)
end

function A270_damage(unit)
    local num = 8
    if Has_A_Item(unit) then
        num = num * 2
    end
    if(num > GetRandomInt(1, 100)) then
        A270_AddSkill(unit)
    end
end