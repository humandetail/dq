local japi = require "jass.japi"
function A087_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local level = GetUnitAbilityLevel(unit, GetId('A087'))
    local index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(unit)
    local defUnit
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    --创建一个单元组
    local unitG = CreateGroup()
   --local angle = AngleBetweenPoints(GetUnitLoc(unit),GetUnitLoc(defUnit))
    local Damage = GetUnitState(unit, UNIT_STATE_LIFE) * 0.1 *level
    --DisplayTextToForce(GetPlayersAll(), "伤害"..math.floor(Damage))
    --设置人马生命值 不小于总血量20%
    local curLife = GetUnitState(unit, UNIT_STATE_LIFE) - Damage
    if(curLife <= GetUnitState(unit, UNIT_STATE_MAX_LIFE)*0.2)then
        curLife = GetUnitState(unit, UNIT_STATE_MAX_LIFE)*0.2
    end
    --DisplayTextToForce(GetPlayersAll(), "当前血量"..math.floor(curLife))
    if(true == TxShow) then
        CreateEffAtLoc("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl",point, 0.5,1)
    end
    SetRealDamagePoint( unit,0,400,loc_x,loc_y,Damage * 2 )
    --把目标区域的单位放入这个单元组
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 400, null)
    --遍历这个单元组
    for _ in _loop_() do
        --使用单元组的第一个
        defUnit = FirstOfGroup(unitG)
        --不满足条件就么了
        if (nil == defUnit) then break end
        --已经用完的移出单元组
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0) then
            if(true == TxShow) then
                CreateEffAtLoc("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", GetUnitLoc(defUnit), 0.5,1)
            end
            --japi.EXEffectMatRotateZ( eff,angle)
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  
    SetUnitState( unit, UNIT_STATE_LIFE,curLife)
end

