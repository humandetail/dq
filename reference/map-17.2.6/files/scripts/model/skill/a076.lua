local japi = require 'jass.japi'

local A076_DamageArr = {}

function A076_Action(unit,skillTarLoc)
    local Index = GetUnitUserData(unit)
    local point =  GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local loc_x = GetUnitX(unit) + 800 * Cos(math.rad(angle))
    local loc_y = GetUnitY(unit) + 800 * Sin(math.rad(angle))
    local point1 = Location(loc_x,loc_y)

    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local skillLv = GetUnitAbilityLevel(unit, GetId('A076'))
    local rate = 1
    if(1 == Game_Mode and Has_A_Item(unit)) then
        rate = 3
        --DisplayTextToForce(GetPlayersAll(), rate)
    end
    local damage = atk * (skillLv + 1) * rate
    A076_DamageArr[Index] = damage
    
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T075', 1, 1 ,"q017")
    SetUnitUserData(temp, Index)
    IssuePointOrderLoc( temp, "shockwave", skillTarLoc )
    --local eff = CreateEffAtLoc("AZ_Monkeykingbattle_Q.MDX",point, 0.5,1)
    if(true == TxShow) then
        local eff = CreateEffAtLoc("AZ_Monkeykingbattle_Q_Impact.MDX",point1, 1,0.7)
        japi.EXEffectMatRotateZ( eff,angle)
    end
   -- japi.EXSetEffectXY(eff1,loc_x,loc_y)
    --DisplayTextToForce(GetPlayersAll(), "进入了溢出") GetLocationX(skillTarLoc)
end

function A076_Damage(unit,defUnit) 
    japi.EXSetEventDamage(0)
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T076', 1, 1 )
    SetUnitUserData(temp, IsInTable(unit, Tower_ALL)) 
    IssueTargetOrder( temp, "thunderbolt", defUnit )
    local buffLv = GetUnitAbilityLevel(unit, GetId('A078'))
   -- DisplayTextToForce(GetPlayersAll(), buffLv)
    --DisplayTextToForce(GetPlayersAll(), skillLv)
    --当前攻击力
    local damage = A076_DamageArr[GetUnitUserData(unit)]
   -- DisplayTextToForce(GetPlayersAll(), atk)
    --伤害计算 = 攻击力X技能等级X如意棒法暴击等级的伤害
    --DisplayTextToForce(GetPlayersAll(), atk)
    if(buffLv > 0) then
        damage = damage * (buffLv * 0.5) + 2.5 * damage
        --CreateTextTagByUnit(damage, 0.03, defUnit)
        local majia = CreateUnitAtLoc(GetOwningPlayer(unit), GetId("q019"), GetUnitLoc(unit), 0)
        UnitApplyTimedLife(majia, GetId("BHwe"), 1)
        SetUnitUserData(majia,IsInTable(unit, Tower_ALL))
        SetRealDamage(majia, defUnit, damage)
    else
        SetRealDamage(unit, defUnit, damage)
    end
    
end