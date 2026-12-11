local A157_DefUnit = {}
local A157_Timers = {}
local A157_Damage = {}
local A157_Number = {}
function A157_Action(unit,defUnit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A157_Timers[index]
    if(timer ~= nil) then
        A157_end(timer)
    end
    timer = CreateTimer()
    local skillLv = GetUnitAbilityLevel(unit, GetId('A157'))
    local time = 2 + skillLv
    A157_Timers[index] = timer
    A157_DefUnit[index] = defUnit
    A157_Number[index] = time
    A157_Damage[index] = GetUnitState(defUnit, UNIT_STATE_LIFE)
    TimerStart(timer, 1, true, A157_time_loop)
    local eff = "falsepromise.mdx"
    --判断是哪个皮肤
    if(GetUnitTypeId(unit) == GetId('G064')) then
        eff = "HAJT3.mdx"
    end
    CreateEffByUnit(eff, defUnit, "chest", time)

    UnitAddAbility(defUnit,GetId("T168"))
    UnitMakeAbilityPermanent( defUnit, true, GetId("T168") )
end

function A157_time_loop()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A157_Timers)
    local defUnit = A157_DefUnit[index]   
    local unit = Tower_ALL[index]
    if(defUnit ~= nil and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
        --如果处于衰老状态则清空此buff 
        if(0 < GetUnitAbilityLevel(defUnit, GetId('B100'))) then
            UnitRemoveAbility( defUnit, GetId("B100"))
        end
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(defUnit), 0, 'T169',1, 1 )
        SetUnitUserData(temp, index)
        IssueTargetOrder( temp, "purge", defUnit )
    else
        A157_end(timer)
        return
    end
    --伤害boom
    A157_Number[index] = A157_Number[index] - 1
    if(A157_Number[index] <= 0)then
        A157_end(timer)
    end
end

function A157_end(timer)
    local index = IsInTable(timer, A157_Timers)
    local defUnit = A157_DefUnit[index] 
    local unit = Tower_ALL[index]
    UnitRemoveAbility( defUnit, GetId("T168"))
    DestroyTimer(timer)
    --做个保护，分开处理单位死了的情况
    if(unit ~= nil) then
        local loc_x
        local loc_y
        local defUnitHp = 0
        local point  
        local rate = 1.2
        --神杖伤害双倍
        if(Has_A_Item(unit)) then
            rate = 2.2
        end
        if(defUnit ~= nil and 0 < GetUnitState(defUnit, UNIT_STATE_LIFE)) then
            defUnitHp = GetUnitState(defUnit, UNIT_STATE_LIFE)
            loc_x = GetUnitX(defUnit)
            loc_y = GetUnitY(defUnit)	
            point = GetUnitLoc(defUnit)
        else
            rate = rate + 0.4
            loc_x = GetUnitX(unit)
            loc_y = GetUnitY(unit)
            point = GetUnitLoc(unit)  
        end
        if(UnitIsHero(defUnit)) then
            rate = rate * 0.5
        end
        local Damage = (A157_Damage[index] - defUnitHp) * rate
        if(Damage > 0) then
            local eff = "shenYuZhe.mdx"
            local rateSkin = 1
            --判断是哪个皮肤
            if(GetUnitTypeId(unit) == GetId('G064')) then
                eff = "HAJT2.mdx"
                rateSkin = 6
            end
            CreateEffAtLoc(eff,point,1,rateSkin)
            SetRealDamagePoint( unit,0,400,loc_x,loc_y,Damage )
        end
    end
    A157_Timers[index] = nil
    A157_DefUnit[index] = nil
    A157_Damage[index] = nil
    A157_Number[index] = nil
end
