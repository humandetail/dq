local japi = require 'jass.japi'
local A336_Timers = {}
local A336_Temp = {}

local function A336_End(timer)
    local index = IsInTable(timer, A336_Timers)
    if(nil ~= A336_Temp[index])then
        RemoveUnit(A336_Temp[index])
    end
    DestroyTimer(timer)
    A336_Timers[index] = nil
    A336_Temp[index] = nil
end

local function A336_time_end()
    local timer = GetExpiredTimer()
    A336_End(timer)
end

local function GetSkillLv(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A336'))
    if(GetUnitTypeId(unit) == GetId('G330')) then
        level = GetUnitAbilityLevel(unit, GetId('A359'))
    end
    return level
end

function A336_Action(unit)
    local index = GetUnitUserData(unit)

    --为了不让放出的分身与真身重合的处理
    local point = PolarProjectionBJ(GetUnitLoc(unit), 100, GetRandomInt(1, 360))
    --GetId("G119") GetUnitTypeId(unit)
    local UnitID = "G119"
    local SkillID = 'A334'
    local SkillID2 = 'A335'
    if(GetUnitTypeId(unit) == GetId('G330')) then
        UnitID = "G329"
        SkillID = 'A357'
        SkillID2 = 'A358'
    end
    local temp = CreateUnit( GetOwningPlayer(unit),GetId(UnitID), GetLocationX(point), GetLocationY(point), GetUnitFacing(unit))
    --给个自定义值
    SetUnitUserData(temp, index)
    --关于物品栏的调整
    UnitRemoveAbility( temp, GetId("AInv") )
    UnitAddAbility( temp, GetId("T569") )
    UnitMakeAbilityPermanent( temp, true, GetId("T569") )

    UnitAddAbility( temp, GetId("P014") )

    --给下经验值
   -- SetHeroXP( temp, 3640890, false )
    --不准得到经验值
    SuspendHeroXP(temp, true)
    
    --修改英雄的技能点
    ModifyHeroSkillPoints( temp, bj_MODIFYMETHOD_SET, 0 )

    --调下透明度
    SetUnitVertexColor(temp, PercentTo255(100), PercentTo255(100), PercentTo255(100), PercentTo255(50))
    --给下装备
    local item
    for i = 1, 6, 1 do
        item = UnitItemInSlot(unit, i - 1)
        --关于弧光的装备限制                不给复制魂玉
        if nil ~= item and GetId('i284') ~= GetItemTypeId(item) and GetId('i285') ~= GetItemTypeId(item) and GetId('y011') ~= GetItemTypeId(item) then
            item = UnitAddItemByIdSwapped(GetItemTypeId(item), temp)
        else
            item = UnitAddItemByIdSwapped(GetId("y020"), temp)
        end
        SetItemDropOnDeath( item, false)
    end

    --给个技能
    if(0 < GetUnitAbilityLevel(unit, GetId(SkillID)))then
        UnitAddAbility( temp, GetId(SkillID) )
        SetUnitAbilityLevel(temp, GetId(SkillID), GetUnitAbilityLevel(unit, GetId(SkillID)))
        UnitMakeAbilityPermanent( temp, true, GetId(SkillID) )
    end
    if(0 < GetUnitAbilityLevel(unit, GetId(SkillID2)))then
        UnitAddAbility( temp, GetId(SkillID2) )
        SetUnitAbilityLevel(temp, GetId(SkillID2), GetUnitAbilityLevel(unit, GetId(SkillID2)))
        UnitMakeAbilityPermanent( temp, true, GetId(SkillID2) )
    end
    --默认开启自动施法
    if(0 < GetUnitAbilityLevel(temp, GetId('T033'))) then
        IssueImmediateOrder( temp, "manashieldon" )
    end
    --让他不能动
    if(IsUnitType(temp, UNIT_TYPE_HERO)) then
        japi.EXSetUnitMoveType( temp, 0x01 )
    end

    --给下属性
    SetHeroStr( temp, GetHeroStr(unit, true), true)
    SetHeroAgi( temp, GetHeroAgi(unit, true), true)
    SetHeroInt( temp, GetHeroInt(unit, true), true)
    SetUnitState( temp, UNIT_STATE_MAX_LIFE, GetUnitState(unit, UNIT_STATE_MAX_LIFE))
    SetUnitState( temp, UNIT_STATE_MAX_MANA, GetUnitState(unit, UNIT_STATE_MAX_MANA))
    SetUnitState( temp, ConvertUnitState(0x12), GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13)))

    local timer = A336_Timers[index]
    if(nil ~= timer) then
        A336_End(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, GetSkillLv(unit) + 9, false, A336_time_end)
    A336_Timers[index] = timer
    A336_Temp[index] = temp
end