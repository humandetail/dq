local KaerKeyToName = {
    [300] = 'A292',
    [210] = 'A293',
    [201] = 'A294',
    [3]   = 'A295',
    [12]  = 'A296',
    [102] = 'A297',
    [120] = 'A298',
    [21]  = 'A299',
    [30]  = 'A300',
    [111] = 'A301'
}

local KaerIDToIndex = {
    [GetId('A292')] = 1,
    [GetId('A293')] = 2,
    [GetId('A294')] = 3,
    [GetId('A295')] = 4,
    [GetId('A296')] = 5,
    [GetId('A297')] = 6,
    [GetId('A298')] = 7,
    [GetId('A299')] = 8,
    [GetId('A300')] = 9,
    [GetId('A301')] = 10
}

local KaerIndexToID = {
    [1]  = GetId('A292'),
    [2]  = GetId('A293'),
    [3]  = GetId('A294'),
    [4]  = GetId('A295'),
    [5]  = GetId('A296'),
    [6]  = GetId('A297'),
    [7]  = GetId('A298'),
    [8]  = GetId('A299'),
    [9]  = GetId('A300'),
    [10] = GetId('A301')
}

local All_Kaer_CD_Arr = {}
local Kaer_Timer_Number = nil
--祈求者的法力球数组
--存储祈求者1~#位置上对应的ID
local Kaer_Ball_Ability = {}
--存储祈求者现在该换掉哪个球了 1~3 循环的
local Kaer_Ball_Progress = {}
--存储祈求者1~3位置上对应的数值，用于切换技能时决定是哪个技能
local Kaer_Ball_Number = {}
local japi = require 'jass.japi'
local A288_Progress = {}

local function kaer_Total_Timer_Start()
    Kaer_Timer_Number = Kaer_Timer_Number + 1
end

function KaerBuildComplete()
    if(nil == Kaer_Timer_Number)then
        Kaer_Timer_Number = 0
        local Kaer_Total_Timer = CreateTimer()
        TimerStart(Kaer_Total_Timer, 1, true, kaer_Total_Timer_Start) 
    end
end

function Save_Kaer_All_CD(unit,skillID)
    local index = GetUnitUserData(unit)
    local skillIndex = KaerIDToIndex[skillID]
    All_Kaer_CD_Arr[index][skillIndex] = Kaer_Timer_Number
end

local function Set_A288_CD(unit)
    local A288_Cd = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, GetId("A288")), 1)

    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local QWE_Lv = iceLv + thunderLv + fireLv
    local cooling = A288_Cd - QWE_Lv * 0.1
    if cooling < 0 then
        cooling = 0
    end
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId("A288")), 1, cooling)
end

function A288_Action(unit)
    local index = GetUnitUserData(unit)
    local CurBall_Ability = Kaer_Ball_Number[index]
    if(nil == CurBall_Ability)then
        CurBall_Ability = {}
        Kaer_Ball_Number[index] = CurBall_Ability
    end
    if(3 > #CurBall_Ability)then
        return
    end
    local All_CurBall_Ability = CurBall_Ability[1] + CurBall_Ability[2] + CurBall_Ability[3]
    local Ability_name = KaerKeyToName[All_CurBall_Ability]
    if nil == Ability_name then
        return
    end
    local abilityId = GetId(Ability_name)
    local skillIndex = KaerIDToIndex[abilityId]

    --当前卡尔的技能切换到哪个了
    if(nil == A288_Progress[index])then
        A288_Progress[index] = 1
    end
    local cur_A288_Progress = A288_Progress[index]
    --当前卡尔的有哪些技能了
    if(nil == Kaer_Cur_Skill[index])then
        Kaer_Cur_Skill[index] = {}
    end
    local cur_Kaer_Skill_Arr = Kaer_Cur_Skill[index]

    --如果是同一个就直接return
    if -1 ~= IsInTable(skillIndex, cur_Kaer_Skill_Arr) and cur_Kaer_Skill_Arr[cur_A288_Progress] ~= skillIndex then 
        return
    end 
    
    if(2 == #cur_Kaer_Skill_Arr)then
        UnitRemoveAbility( unit, KaerIndexToID[cur_Kaer_Skill_Arr[cur_A288_Progress]])
    end

    UnitAddAbility(unit, abilityId)
    UnitMakeAbilityPermanent( unit, true, abilityId)
    local skillMaxCD = japi.EXGetAbilityDataReal(japi.EXGetUnitAbility(unit, abilityId), 1, 105)
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, abilityId), 1, skillMaxCD)
    ItemAndSkill_LingLong(unit,abilityId)
    skillMaxCD = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, abilityId), 1)

    if nil == All_Kaer_CD_Arr[index] then
        All_Kaer_CD_Arr[index] = {}
    end
    --当前卡尔的全技能CD数据
    local cur_Kaer_CD_Arr = All_Kaer_CD_Arr[index]
    if nil == cur_Kaer_CD_Arr[skillIndex] then
        cur_Kaer_CD_Arr[skillIndex] = 0
    end
    local skillUserTime = cur_Kaer_CD_Arr[skillIndex]

    local cooling = skillMaxCD - Kaer_Timer_Number + skillUserTime

    if(0 == skillUserTime or cooling <= 0 )then
        cooling = 0
        cur_Kaer_CD_Arr[skillIndex] = 0
    end
    japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, abilityId), 1, cooling)

    cur_Kaer_Skill_Arr[cur_A288_Progress] = skillIndex
    cur_A288_Progress = cur_A288_Progress + 1
    if(2 < cur_A288_Progress)then
        cur_A288_Progress = 1
    end

    A288_Progress[index] = cur_A288_Progress
    Kaer_Cur_Skill[index] = cur_Kaer_Skill_Arr
    All_Kaer_CD_Arr[index] = cur_Kaer_CD_Arr

    delayTimeRunFunc( Set_A288_CD, 0.1, {unit})
end

function A285_A287_Ball(unit,number,type)
    local index = GetUnitUserData(unit)
    local CurBall = Kaer_Ball_Ability[index]
    local CurBall_Number = Kaer_Ball_Progress[index]
    local CurBall_Ability = Kaer_Ball_Number[index]
    if(nil == CurBall)then
        CurBall = {}
    end
    if(nil == CurBall_Number)then
        CurBall_Number = 1
    end
    if(nil == CurBall_Ability)then
        CurBall_Ability = {}
    end
    if(3 == #CurBall)then
        UnitRemoveAbility( unit, CurBall[CurBall_Number])
    end

    --以下的计算是为了保证祈求者三个球一直在三个不同的位置上运行。
    local AbilityNum = 500
    if(GetUnitTypeId(unit) == GetId('G102')) then
        AbilityNum = 490
    end
    AbilityNum = AbilityNum + CurBall_Number + type * 3
    local Ability_name = "T"..AbilityNum
    
    UnitAddAbility(unit, GetId(Ability_name))
    UnitMakeAbilityPermanent( unit, true, GetId(Ability_name) )
    CurBall[CurBall_Number] = GetId(Ability_name)
    CurBall_Ability[CurBall_Number] = number
    CurBall_Number = CurBall_Number + 1
    if(3 < CurBall_Number)then
        CurBall_Number = 1
    end
    Kaer_Ball_Ability[index] = CurBall
    Kaer_Ball_Progress[index] = CurBall_Number
    Kaer_Ball_Number[index] = CurBall_Ability
end

function GetBallLvToUnit(unit)
    local skinType = 0
    if(GetUnitTypeId(unit) == GetId('G102')) then
        skinType = 1
    end
    local iceLv = GetUnitAbilityLevel(unit, GetId('A285'))
    local thunderLv = GetUnitAbilityLevel(unit, GetId('A286'))
    local fireLv = GetUnitAbilityLevel(unit, GetId('A287'))
    return skinType,iceLv,thunderLv,fireLv
end





