A068_Timer = {}
local A068_ATK_count = {}
local A068_ATK_Timer = {}
local A068_ATK_YS = {}
local japi = require "jass.japi"

local function getLimitCd(skillLv)
    local limitCd = 0
    if(1 == skillLv) then
        limitCd = 7
    elseif(2 == skillLv) then
        limitCd = 6
    elseif(3 == skillLv) then
        limitCd = 5
    elseif(4 == skillLv) then
        limitCd = 4
    elseif(5 == skillLv) then
        limitCd = 2
    elseif(6 == skillLv) then
        limitCd = 0.1
    end
    return limitCd
end
function A068_Action1(attacker, defUnit , damage)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    

    local flag = 0.5
    local range = 500
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    local unit
    local effLoc
    local moneyFlag
    local cdCount = 0
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and unit ~= defUnit and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            moneyFlag = 1
            if(GetUnitTypeId(unit) == GetId('m999') or GetUnitTypeId(unit) == GetId('m998')) then
                moneyFlag = 0.8
            end
            cdCount = cdCount + 1
            SetRealDamage(attacker, unit, damage * flag * moneyFlag)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    local skillLv
    local skillID
    if(GetUnitTypeId(attacker) == GetId('G059')) then
        skillID = 'A149'
    else
        skillID = 'A068'
    end
    skillLv = GetUnitAbilityLevel(attacker, GetId(skillID))
    if(0 >= skillLv) then
        return
    end
    local coolCD = japi.EXGetAbilityState(japi.EXGetUnitAbility(attacker, GetId(skillID)), 1)

    --限制小小战棍冷却CD
    local limitCd = getLimitCd(skillLv)
    if(0 < coolCD) then
        if(limitCd < coolCD) then
            if(limitCd > coolCD - cdCount) then
                coolCD = limitCd
            else
                coolCD = coolCD - cdCount
            end
        end
    end

    if(0 > coolCD) then
        coolCD = 0
    end
    japi.EXSetAbilityState(japi.EXGetUnitAbility(attacker, GetId(skillID)), 1, coolCD)
end

local function Skill_End( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A068_Timer)
    local unit = Tower_ALL[index]
    if(nil ~= unit and GetUnitTypeId(unit) == GetId('H021')) then
        AddUnitAnimationProperties( unit, "upgrade", false )
    end
    DestroyTimer(timer)
    A068_Timer[index] = nil
end

local function ATK_Over()
    local timer = GetExpiredTimer()
    local key = IsInTable(timer, A068_ATK_Timer)
    local addSTR = A068_ATK_count[key]
    local index = A068_ATK_YS[key]
    local unit = Tower_ALL[index]
    if(nil ~= unit) then
        SetHeroStr( unit, GetHeroStr(unit, false) - addSTR, true )
    end
    DestroyTimer(timer)
    A068_ATK_Timer[key] = nil
    A068_ATK_YS[key] = nil
    A068_ATK_count[key] = 0
end

function A068_Use()
    local unit = GetTriggerUnit()
    local index = IsInTable(unit, Tower_ALL)
    if(GetUnitTypeId(unit) == GetId('H021')) then
        AddUnitAnimationProperties( unit, "upgrade", true )
    else
        CreateEffByUnit("AZ_silingfashi02_D2.mdx", unit, "origin", 1, 1)
    end
    local addSTR = 0
    local level
    if(GetUnitTypeId(unit) == GetId('G059')) then
        level = GetUnitAbilityLevel(unit, GetId('A149'))
    else
        level = GetUnitAbilityLevel(unit, GetId('A068'))
    end
    if(1 == level) then
        addSTR = 20
    elseif(2 == level) then
        addSTR = 35
    elseif(3 == level) then
        addSTR = 50
    elseif(4 == level) then
        addSTR = 65
    elseif(5 == level) then
        addSTR = 80
    elseif(6 == level) then
        addSTR = 100
    end
    local timer = CreateTimer()
    TimerStart(timer, 5, false, ATK_Over)
    local key = AddArrAny(A068_ATK_Timer, timer)
    A068_ATK_count[key] = addSTR
    A068_ATK_YS[key] = index
    SetHeroStr( unit, GetHeroStr(unit, false) + addSTR, true )
    
    timer = A068_Timer[index]
    if(nil ~= timer) then
        DestroyTimer(timer)
    end
    timer = CreateTimer()
    TimerStart(timer, 5, false, Skill_End)
    A068_Timer[index] = timer
end



