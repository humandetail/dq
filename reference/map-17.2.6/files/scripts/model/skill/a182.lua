local A182_Arm = {}
local A182_Count = {}
local A182_timer = {}
local A182_defunit = {}

local function A182_Arr(Arr,index)
    if(nil == Arr[index]) then
        local Brr = {}
        Arr[index] = Brr
    end
end
--特殊技能
local function A182_Add_Count(unit,defUnit,index,count)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A182'))
    if(nil ~= unit and 0 < A182_Count[index][count]) then
        if(12 <= A182_Count[index][count])then
            local damageFlg = 4 + math.floor(GetHeroInt(unit, true) / 50)
            local damage = 0.01 * damageFlg * GetUnitState(defUnit, UNIT_STATE_MAX_LIFE)
            if(2 == Game_Mode and UnitIsHero(defUnit)) then
                damage = damage / 4
            end
            SetPhyDamage( unit, defUnit, damage )
            CreateTextTagByUnit(A182_Count[index][count] .. "层针刺", 0.025, defUnit)
            -- DisplayTextToForce(GetPlayersAll(), "第十层" )
        elseif(10 == A182_Count[index][count])then
            local defUnit_Life = GetUnitState(defUnit, UNIT_STATE_LIFE)
            local defUnit_Life_Max = GetUnitState(defUnit, UNIT_STATE_MAX_LIFE)
            if (defUnit_Life < 0.2 * defUnit_Life_Max) then
                UnitKillUnit(unit, defUnit)
            else
                SetPhyDamage( unit, defUnit, 0.3*defUnit_Life )
            end
            CreateTextTagByUnit(A182_Count[index][count] .. "层针刺", 0.025, defUnit)
            -- DisplayTextToForce(GetPlayersAll(), "第九层" )
        elseif(7 == A182_Count[index][count])then
            local damage = (200 * skillLv + GetHeroStr(unit, true)) * A182_Count[index][count]
            SetPhyDamage( unit, defUnit, damage )
            CreateTextTagByUnit(A182_Count[index][count] .. "层针刺", 0.025, defUnit)
            -- DisplayTextToForce(GetPlayersAll(), "第七层" )
        elseif(5 == A182_Count[index][count])then
            local point = GetUnitLoc(defUnit)
            local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T197', 1, 1)
            SetUnitUserData(temp, index)  
            IssueTargetOrder(temp, "thunderbolt", defUnit )
            CreateTextTagByUnit(A182_Count[index][count] .. "层针刺", 0.025, defUnit)
            -- DisplayTextToForce(GetPlayersAll(), "第五层" )
        end
    end
end

local function A182_End()
    local timer = GetExpiredTimer()
    local index = 0
    local count = 0
    for i,v in pairs(A182_timer) do
        count = IsInTable(timer, A182_timer[i])
        if(-1 ~= count) then
            index = i
            break
        end
    end
    --DisplayTextToForce(GetPlayersAll(), "index  " .. index)
    local defUnit = A182_defunit[index][count]
    DestroyTimer(timer)
    A182_Arm[index][count] = nil
    A182_Count[index][count] = nil
    A182_timer[index][count] = nil
    A182_defunit[index][count] = nil
end

function A182_Action(unit)
    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A182'))
    if(GetUnitTypeId(unit) == GetId('G100')) then
        skillLv = GetUnitAbilityLevel(unit, GetId('A281'))
    end
    local A183_skillLv = GetUnitAbilityLevel(unit, GetId('A183'))
    local unitG = CreateGroup()
    local mon
    local count
    local A182_Max_Count = 4
    if 1 == A183_skillLv then
        A182_Max_Count = 5
    elseif 2 == A183_skillLv then
        A182_Max_Count = 6
    elseif 3 == A183_skillLv then
        A182_Max_Count = 7
    elseif 4 == A183_skillLv then
        A182_Max_Count = 8
    elseif 5 == A183_skillLv then
        A182_Max_Count = 10
    elseif 6 == A183_skillLv then
        A182_Max_Count = 12
    end
    local trig_flag = false
    local damage_basics = 200 * skillLv + GetHeroStr(unit, true)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then    
            A182_Arr(A182_Arm,index)
            A182_Arr(A182_timer,index)
            A182_Arr(A182_Count,index)
            A182_Arr(A182_defunit,index)
            trig_flag = false
            --根据技刺针扫射的层数设置伤害
            if(-1 ~= IsInTable(mon,A182_defunit[index]))then
                count = IsInTable(mon,A182_defunit[index])
                A182_Count[index][count] = A182_Count[index][count]  + 1  
                if( A182_Max_Count < A182_Count[index][count]) then
                    A182_Count[index][count] = A182_Max_Count
                    if(6 > A183_skillLv) then
                        trig_flag = true
                    end
                end
            else
                count = AddArrAny(A182_defunit[index],mon)
                A182_Count[index][count] = 1
            end
            local damage = damage_basics * A182_Count[index][count]
            A182_Arm[index][count] = damage
            SetPhyDamage( unit, mon, damage )
            if(GetHeroInt(unit, true) <= GetHeroStr(unit, true) and  GetHeroAgi(unit, true) <= GetHeroStr(unit, true) and false == trig_flag) then
                A182_Add_Count(unit,mon,index,count)
            end
            local timer
            if(nil ~= A182_timer[index][count]) then
                DestroyTimer(A182_timer[index][count])
                timer = CreateTimer()
                TimerStart(timer, 8, false, A182_End)
                A182_timer[index][count] = timer
            else    
                timer = CreateTimer()
                TimerStart(timer, 8, false, A182_End)
                A182_timer[index][count] = timer
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end