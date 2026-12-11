local japi = require "jass.japi"
local A106_Number = {}
local A106_Timers = {}
local A106_TarLoc = {}

--静电场
function A105_Action(unit)
    local level = GetUnitAbilityLevel(unit, GetId('A105'))
    if level <= 0 then
        return
    end
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local unitG = CreateGroup()
    local curNum = 0.15
    local effName = "T578.mdx"
    local loc = "head"
    if(GetUnitTypeId(unit) == GetId('G048')) then
        effName = "T562.mdx"
        loc = "orign"
    end
    local defUnit
    local Damage = 0
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 1000, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0) then
            Damage = GetUnitState(defUnit,UNIT_STATE_LIFE) * curNum + level * 300
            if(Damage > 0 and UnitIsHero(defUnit))then
                Damage = Damage / 2
            end
            if(2 == Game_Mode) then
                Damage = Damage / 2
            end
            if(true == TxShow) then
                CreateEffByUnit(effName, defUnit, loc, 1)
            end
            SetRealDamage(unit, defUnit, Damage)
          --  SetMagicDamage(unit, defUnit,level * 300)
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)
end 

local function A106_TimeOver(index)
    local timer = A106_Timers[index]
    DestroyTimer(timer)
    A106_Timers[index] = nil
    A106_TarLoc[index] = nil
    A106_Number[index] = nil
end

local function A106_Skill()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A106_Timers)
    local unit = Tower_ALL[index]
    local Number = A106_Number[index]
    local skillTarLoc = A106_TarLoc[index]
    --战争践踏马甲
    local tempSkill = "T786"
    if(GetUnitTypeId(unit) == GetId('G048')) then
        tempSkill = "T787"
    end
    
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), skillTarLoc, 0, tempSkill, 1, 1 )
    SetUnitUserData(temp, index)
    IssueImmediateOrder( temp,"stomp")
    local size = GetNumDecimal(GetRandomReal(0.25, 0.6), 2)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local num_x = GetRandomInt(-200, 200)
    local num_y = GetRandomInt(-200, 200)
    skillTarLoc = Location(loc_x + num_x,loc_y + num_y)
    CreateEffAtLoc("T2412.MDX", skillTarLoc, 0.3,size)
    Number = Number + 1
    A106_Number[index] = Number
    if (20 <= Number) then 
        A106_TimeOver(index)
    end
end

--雷云效果
function A106_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local timer = A106_Timers[index]
    if nil ~= timer then
        A106_TimeOver(index)
    end
    timer = CreateTimer()
    A106_TarLoc[index] = skillTarLoc
    A106_Number[index] = 0
    A106_Timers[index] = timer
    TimerStart(timer, 0.5, true, A106_Skill)
    if(true == TxShow) then
        local effName = "22211.mdx"
        local effScale = 4.5
        local effTime = 5
        if(GetUnitTypeId(unit) == GetId('G048')) then
            effName = "ZSLY.MDX"
            effScale = 1
            effTime = 10
        end
        CreateEffAtLoc(effName, skillTarLoc, effTime,effScale)
    end
end