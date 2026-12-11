local i302_Unit = {}
local i302_Timer = {} 
local japi = require 'jass.japi'

local function i302_Time_Over()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, i302_Timer)
    DestroyTimer(timer)
    i302_Unit[index] = nil
    i302_Timer[index] = nil
end

function i302_Action( attacker, defUnit)
    local randomFlag = 12
    if randomFlag < GetRandomInt( 1, 100 ) then
        return
    end
    if false == IsKillCdSkill(attacker) then
        local index = IsInTable(attacker, i302_Unit)
        if(-1 ~= index) then
            return
        end
        index = AddArrAny(i302_Unit, attacker)
        local timer = CreateTimer()
        TimerStart(timer, 0.3, false, i302_Time_Over)
        i302_Timer[index] = timer
    end
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)		
    local HeroAgi = GetHeroAgi(attacker, true)
    local range = GetUnitState(attacker, ConvertUnitState(0x16))
    local rangeFlag = 1000
    if 1 == Game_Mode then
        rangeFlag = 200
    end
    local Damage = HeroAgi * 11 * range / rangeFlag
  
    if 0 < GetUnitAbilityLevel(attacker, GetId('B251')) or
       0 < GetUnitAbilityLevel(attacker, GetId('B250')) or
       0 < GetUnitAbilityLevel(attacker, GetId('B249')) or
       0 < GetUnitAbilityLevel(attacker, GetId('B248')) or
       0 < GetUnitAbilityLevel(attacker, GetId('B247')) or
       0 < GetUnitAbilityLevel(attacker, GetId('B246')) then
        Damage = Damage * 1.3
    end
    --DisplayTextToForce(GetPlayersAll(), "进入了溢出"..Damage)
    --DisplayTextToForce(GetPlayersAll(), "进入了溢出"..Damage)
    SetRealDamagePoint( attacker,0,450,loc_x,loc_y,Damage )
    if(true == TxShow) then
        local eff = CreateEffAtLoc("Abilities\\Spells\\NightElf\\Starfall\\StarfallTarget.mdl", GetUnitLoc(defUnit), 1,2)
        japi.EXSetEffectSpeed(eff,2)
    end
end


