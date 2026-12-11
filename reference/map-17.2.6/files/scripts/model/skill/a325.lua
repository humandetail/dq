local A325_Timer = {}
local A325_Number = {}

local function A325_earthquake_end(index)
    local timer = A325_Timer[index]
    if(nil ~= timer)then
        DestroyTimer(timer)
    end
    A325_Timer[index] = nil
    A325_Number[index] = nil
end

local function A325_earthquake_start()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A325_Timer)
    local unit = Tower_ALL[index]
    A325_Number[index] = A325_Number[index] + 1

    local level
    ----------------------
    if(GetUnitTypeId(unit) == GetId('G274')) then
        if(3 > A325_Number[index] and 1 <= A325_Number[index])then
            level = 1
            CreateEffByUnit("A325_2.mdx", unit, "origin", 0.17)
        elseif(5 > A325_Number[index] and 3 <= A325_Number[index])then
            level = 2
            CreateEffByUnit("A325_1.mdx", unit, "origin", 0.17)
        else
            level = 3
            CreateEffByUnit("A325_3.mdx", unit, "origin", 2)--填这个没用改不了
        end
    else
        if(3 > A325_Number[index] and 1 <= A325_Number[index])then
            level = 1
            CreateEffByUnit("epipulse_1_4.mdx", unit, "origin", 0.1)
        elseif(5 > A325_Number[index] and 3 <= A325_Number[index])then
            level = 2
            CreateEffByUnit("epipulse_5_8.mdx", unit, "origin", 0.1)
        else
            level = 3
            CreateEffByUnit("epipulse_9_12.mdx", unit, "origin", 0.1)
        end
    end


    -----------------------

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T544', level, 1.5, 'q100' )
    SetUnitUserData(temp, index)
    IssueImmediateOrder( temp, "thunderclap")

    local damage = GetHeroStr(unit, true) * (GetUnitAbilityLevel(unit, GetId('A325')) * 2 + 1)
    SetMagicDamagePoint( unit,0,(level*200+300),GetUnitX(unit),GetUnitY(unit), damage)

    local number = 6
    if(Has_A_Item(unit)) then
        number = 12
    end

    if (number <= A325_Number[index]) then 
        A325_earthquake_end(index)
    end
end

local function A325_Casting(unit)
    local index = GetUnitUserData(unit)
    local number = 0
    local timer = A325_Timer[index]
    if(nil ~= timer)then
        A325_earthquake_end(index)
    end
    timer = CreateTimer()
    TimerStart(timer, 0.4, true, A325_earthquake_start)
    A325_Timer[index] = timer
    A325_Number[index] = number
end

function A325_Action(unit)
    delayTimeRunFunc(A325_Casting,1.6,{unit})
end