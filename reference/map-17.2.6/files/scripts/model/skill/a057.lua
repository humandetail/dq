local japi = require "jass.japi"
A057_Count = {}
local A057_Timer = {}

local function CD_time_Handler( )
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A057_Timer)
    local unit = Tower_ALL[index]
    if(nil ~= unit) then
        --返还50%冷却
        local skillCD = japi.EXGetAbilityState(japi.EXGetUnitAbility(unit, GetId('A057')), 1)
        japi.EXSetAbilityState(japi.EXGetUnitAbility(unit, GetId('A057')), 1, skillCD * 0.5)
        local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T220', 1, 1 )
        IssueTargetOrder( temp, "innerfire", unit ) 
    end
    DestroyTimer(timer)
    A057_Timer[index] = nil
end


function A057_Action( defUnit )
    local skillUnit = GetTriggerUnit()
    local defHp = GetUnitState( defUnit, UNIT_STATE_LIFE)
    local index = IsInTable(skillUnit, Tower_ALL)
    local UnitHp = GetUnitState( skillUnit, UNIT_STATE_MAX_LIFE)
    local randomNum = GetRandomInt(3, 8)
    local point = GetUnitLoc(skillUnit)
    local skillLv = 2
    --以前的血量折算成倍数
    if(nil ~= A057_Count[index] and 0 < A057_Count[index]) then
        randomNum = randomNum * (A057_Count[index] + 1)
    end
    if(defHp < UnitHp * randomNum and GetUnitTypeId(defUnit) ~= GetId('m999') and GetUnitTypeId(defUnit) ~= GetId('m998')) then
        local loc_x = GetUnitX(defUnit)
        local loc_y = GetUnitY(defUnit)
        local defMaxHp = GetUnitState( defUnit, UNIT_STATE_MAX_LIFE)
        --斩杀
        skillLv = 1
        UnitKillUnit(skillUnit, defUnit)
        if(1 < randomNum) then
            CreateTextTagByUnit("x" .. randomNum .. "血量斩杀", 0.03, defUnit)
        end
        local A057_eff = "Eff_FW_3.MDX"
        if(true == TxShow and GetUnitTypeId(skillUnit) == GetId('G067') ) then
            A057_eff = "Eff_FW_4.MDX"
        end
        CreateEffAtLoc(A057_eff, GetUnitLoc(defUnit), 0.8, 1.3)
        SetPhyDamagePoint( skillUnit,0,500,loc_x,loc_y,defMaxHp )
        
        local timer = A057_Timer[index]
        if(nil ~= timer) then
            DestroyTimer(timer)
        end
        timer = CreateTimer()
        TimerStart(timer, 0.1, false, CD_time_Handler)
        A057_Timer[index] = timer

        if(nil ~= A057_Count[index] and 0 < A057_Count[index]) then
--[[             SetUnitState(skillUnit, UNIT_STATE_MAX_LIFE, GetUnitState( skillUnit, UNIT_STATE_MAX_LIFE) - A057_Count[index])
            SetUnitState( skillUnit, UNIT_STATE_LIFE, GetUnitState( skillUnit, UNIT_STATE_MAX_LIFE)) ]]
            A057_Count[index] = 0
        end
    else
        SetPhyDamage( skillUnit, defUnit, UnitHp * 0.8 )
        if(true == TxShow) then
            CreateEffByUnit("Abilities\\Spells\\Orc\\SpiritLink\\SpiritLinkTarget.mdl", defUnit, "overhead", 0.8)
        end
        if(Has_A_Item(skillUnit)) then
            if(nil == A057_Count[index]) then
                A057_Count[index] = 0
            end
   --[[          local beforeLife = UnitHp - A057_Count[index]
            A057_Count[index] = A057_Count[index] + beforeLife
            SetUnitState(skillUnit, UNIT_STATE_MAX_LIFE, GetUnitState( skillUnit, UNIT_STATE_MAX_LIFE) + beforeLife)
            SetUnitState( skillUnit, UNIT_STATE_LIFE, GetUnitState( skillUnit, UNIT_STATE_MAX_LIFE)) ]]

            A057_Count[index] = A057_Count[index] + 1
        end
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, 'T410', skillLv, 0.5 )
    IssueTargetOrder( temp, "bloodlust", skillUnit )
end