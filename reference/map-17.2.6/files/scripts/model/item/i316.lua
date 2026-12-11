local japi = require 'jass.japi'
local i316_Timer = {}

local function defUnit_Num(attacker)
    -- local point = GetUnitLoc(attacker)
     local Unit
     local Num_defUnit = 0
     local loc_x = GetUnitX(attacker)
     local loc_y = GetUnitY(attacker)
     local unitG = CreateGroup()
     GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
     for _ in _loop_() do
         Unit = FirstOfGroup(unitG)
         if (nil == Unit) then break end
         GroupRemoveUnit(unitG, Unit)
         if(IsUnitOwnedByPlayer(Unit, Player(11)) and 0 < GetUnitState(Unit, UNIT_STATE_LIFE)) then
            if true == UnitIsHero(Unit) then
                if(GetUnitTypeId(Unit) == GetId('m999') or GetUnitTypeId(Unit) == GetId('m998')) then
                    Num_defUnit = Num_defUnit + 3
                    --DisplayTextToForce(GetPlayersAll(), "shuliang")
                else
                    Num_defUnit = Num_defUnit + 5
                end
            else
                Num_defUnit = Num_defUnit + 1
            end
         end
     end
     GroupClear(unitG)
     DestroyGroup(unitG)
     --DisplayTextToForce(GetPlayersAll(), "shuliang"..Num_defUnit)
     return Num_defUnit
end

local function i316_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i316_Timer)
    DestroyTimer(timer)
    i316_Timer[index] = nil
end

--斩敌巨斧近战
function i316_Action(attacker, defUnit)
    if(nil == attacker) then
        return
    end

    local index = GetUnitUserData(attacker)
    local timer = i316_Timer[index]
    if nil ~= timer then
        return
    end
    local atkSpeed = GetUnitState(attacker, ConvertUnitState(0x51))
    local cdTime = 3.1 - 0.3 * R2I(atkSpeed)
    if cdTime < 1.7 then
        cdTime = 1.7
    end
    --DisplayTextToForce(GetPlayersAll(), "紫苑爆发"..cdTime)
    timer = CreateTimer()
    TimerStart(timer,cdTime, false, i316_Time_Over)
    i316_Timer[index] = timer
    --DisplayTextToForce(GetPlayersAll(), "进入了溢出"..Damage)
    local defNum
    if(IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        defNum = defUnit_Num(attacker)
    else
        defNum = defUnit_Num(defUnit)
    end
    -- DisplayTextToForce(GetPlayersAll(), "外2")
    if(defNum <= 0) then
        return
    end
    --斩敌巨斧的最大数量限制在15个
    if(13 < defNum) then
        defNum = 15
    end
    local loc_x = GetUnitX(attacker)
    local loc_y = GetUnitY(attacker)		
    local HeroStr = GetHeroStr(attacker, true)
    local HeroAgi = GetHeroAgi(attacker, false)
    local SvalueA = HeroStr - HeroAgi*0.5
    if(SvalueA < 0)then
        SvalueA = 0
    end 
    local Damage
    --斩敌巨斧近战 
    local eff
    local rate = 7
    local curLife = GetUnitState(attacker, UNIT_STATE_LIFE)
    local angle = AngleBetweenPoints(GetUnitLoc(attacker),GetUnitLoc(defUnit))
    if(IsUnitType(attacker, UNIT_TYPE_MELEE_ATTACKER)) then
        Damage = SvalueA*rate*defNum + curLife * 0.6
        SetPhyDamagePoint( attacker,0,440,loc_x,loc_y,Damage )
        if(true == TxShow) then
            eff = CreateEffAtLoc("ZhanDi.mdx", GetUnitLoc(attacker), 0.5,1)
            japi.EXEffectMatRotateZ( eff,angle)
        end
        --japi.EXSetEffectSpeed(eff,2)

    --斩敌巨斧远程 
    else
        Damage = SvalueA*rate*defNum * 0.7 + curLife * 0.6
        SetPhyDamagePoint( attacker,0,310,GetUnitX(defUnit),GetUnitY(defUnit),Damage )
        if(true == TxShow) then
            eff = CreateEffAtLoc("AZ_RuanZhan.mdx", GetUnitLoc(defUnit), 1,1)
            --japi.EXEffectMatRotateZ( eff,angle)
            --japi.EXSetEffectSpeed(eff,2)
        end
    end
    CreateTextTagByUnit(math.ceil(Damage*1.75), 0.03, attacker)
end


 