local japi = require "jass.japi"
local A081_Timer = {} 
local addAtk = 400   --每级船长加的攻击
local oneCd = 0.5  -- 每学1级技能Cd减少时间
local function A081_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A081_Timer)
    local attacker = Tower_ALL[index]
    local skillLv = GetUnitAbilityLevel(attacker, GetId('A081'))
    SetUnitState(attacker, ConvertUnitState(0x13), GetUnitState(attacker, ConvertUnitState(0x13)) + addAtk*skillLv)
    if(GetUnitTypeId(attacker) == GetId('G090')) then
        UnitAddAbility(attacker, GetId("T427"))
        UnitMakeAbilityPermanent(attacker, true, GetId("T427"))
    else
        UnitAddAbility(attacker, GetId("T082"))
        UnitMakeAbilityPermanent(attacker, true, GetId("T082"))
    end
    DestroyTimer(timer)
    A081_Timer[index] = nil
end

function A081_Action(attacker, defUnit)
    local index = IsInTable(attacker, Tower_ALL)
    local skillLv = GetUnitAbilityLevel(attacker, GetId('A081'))
    if(-1 == index) then
        return
    end
    local timer = A081_Timer[index]
    if(nil ~= timer) then
        return
    end
    timer = CreateTimer()
    TimerStart(timer, 2.5 + oneCd * (6 - skillLv), false, A081_Time_Over)
    A081_Timer[index] = timer

    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    local atk = GetUnitState(attacker, ConvertUnitState(0x12)) + GetUnitState(attacker, ConvertUnitState(0x13))
    --暂定5*技能等级倍基础攻击力
    --local atk = GetUnitState(attacker, ConvertUnitState(0x12))*skillLv*5 + GetUnitState(attacker, ConvertUnitState(0x13))
    local flag = 1
    if(1 == Game_Mode and Has_A_Item(attacker)) then
        flag = 2
    end
   -- DisplayTextToForce(GetPlayersAll(), flag)
    local range = 650
    --local rate = (0.8 + skillLv * 0.7) * flag  --神圣伤害倍数
    local rate = (0.7 + skillLv * 0.3)*flag  --神圣伤害倍数
    --local rate = flag
    local damage = atk * rate
    --和狂战叠加
    if(nil ~= HasItem(attacker, GetId('i209'))) then
        --flag = 1.9
        SetRealDamagePoint( attacker,0,520,loc_x,loc_y,0.9 * damage )
    elseif(nil ~= HasItem(attacker, GetId('i115'))) then
        --flag = 1.45
        SetRealDamagePoint( attacker,0,380,loc_x,loc_y,0.45 * damage )
    end
   -- CreateTextTagByUnit(damage, 0.03, attacker)
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    SetRealDamagePoint( attacker,0,range,loc_x,loc_y,damage )
    local unit
    for _ in _loop_() do
        unit = FirstOfGroup(unitG)
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            if(true == TxShow) then
                if(GetUnitTypeId(attacker) == GetId('G090')) then
                    CreateEffByUnit("AZ_CocoChristmas_D_Impact.mdx",unit, "head",1,2)
                else
                    CreateEffByUnit("ShuiDaoHands.mdx",unit, "overhead",1,2)
                end
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    --砍完这刀删除水刀技能
    UnitRemoveAbility( attacker, GetId('T427'))
    UnitRemoveAbility( attacker, GetId('T082'))
    --并且扣除掉水刀加的攻击力
    SetUnitState(attacker, ConvertUnitState(0x13), GetUnitState(attacker, ConvertUnitState(0x13)) - addAtk*skillLv)
end

function A081_Study(attacker)
    --刚学习技能时给一次水刀
    if (GetUnitAbilityLevel(attacker, GetId('A081')) == 1) then
        if(GetUnitTypeId(attacker) == GetId('G090')) then
            UnitAddAbility(attacker, GetId("T427"))
            UnitMakeAbilityPermanent(attacker, true, GetId("T427"))
        else
            UnitAddAbility(attacker, GetId("T082"))
            UnitMakeAbilityPermanent(attacker, true, GetId("T082"))
        end
    end
    --水刀持续时间内才加攻击
    if(GetUnitAbilityLevel(attacker, GetId('T082')) > 0 or GetUnitAbilityLevel(attacker, GetId('T427')) > 0)then
        SetUnitState(attacker, ConvertUnitState(0x13), GetUnitState(attacker, ConvertUnitState(0x13)) + addAtk)
    end
end