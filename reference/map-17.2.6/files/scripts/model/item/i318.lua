local i318_Sign = {}

function i318_Action(unit,skillTarLoc)
    local Range = 400
    local damage = 6000
    local rate = 6
    local realRateHero = 0.01
    local realRateMon = 0.03
    local HeroInt = GetHeroInt(unit, true)
    local cur_mana = GetUnitState(unit, UNIT_STATE_MANA)
    if(HasItem(unit, GetId('i320'))) then
        Range = 600
        rate = 6
        damage = 7000 + HeroInt * rate + cur_mana * 0.25
        realRateMon = 0.06
        realRateHero = 0.03
    elseif(HasItem(unit, GetId('i319'))) then
        Range = 500
        rate = 5
        damage = 5000 + HeroInt * rate + cur_mana * 0.2
        realRateMon = 0.04
        realRateHero = 0.02
    else 
        Range = 400
        rate = 4
        damage = 3000 + HeroInt * rate + cur_mana * 0.15
        realRateMon = 0.02
        realRateHero = 0.01
    end
    --DisplayTextToForce(GetPlayersAll(), damage)
    --local maJia = CreateUnitAtLoc(GetOwningPlayer(unit), GetId("q001"), skillTarLoc, 0)
    --UnitApplyTimedLife(maJia, GetId("BHwe"), 1)
    
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    --local loc_x = GetUnitX(maJia)
    --local loc_y = GetUnitY(maJia)
    SetMagicDamagePoint( unit,0,Range,loc_x,loc_y,damage )
    if(true == TxShow) then
        CreateEffAtLoc("AZ_LordGarithosPF_W1.mdx", skillTarLoc, 0.5,1 + 0.15*(rate - 4))
    end
    --创建一个单元组
    local unitG = CreateGroup()
    local defUnit
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, Range, null)
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if(IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit, UNIT_STATE_LIFE) > 0 ) then
            if (UnitIsHero(defUnit)) then
                SetRealDamage(unit, defUnit, GetUnitState(defUnit, UNIT_STATE_LIFE)*realRateHero)
            else
                SetRealDamage(unit, defUnit, GetUnitState(defUnit, UNIT_STATE_LIFE)*realRateMon)
            end 
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)
    --夏季战令 灰烬兜帽
    Mall_ActivityTask_Update_Sum(GetOwningPlayer(unit),6,1)
end

function i318_AddSign(unit)
    if(GetHeroInt(unit, true) < GetHeroAgi(unit, true) or  GetHeroInt(unit, true) < GetHeroStr(unit, true)) then
        return
    end
    local chufaNum = 4
    if 1 == Game_Mode then
        chufaNum = 2
    end
    local index = GetUnitUserData(unit)
    if(nil == i318_Sign[index] or 0 == i318_Sign[index]) then
        i318_Sign[index] = 1
    elseif(chufaNum <= i318_Sign[index]) then
        local unitG = CreateGroup()
        local loc_x = GetUnitX(unit)
        local loc_y = GetUnitY(unit)
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 750, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            i318_Sign[index] = 0
            targetLoc = GetUnitLoc(tarGetUnit)
            i318_Action(unit,targetLoc)
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
    else
        i318_Sign[index] = i318_Sign[index] + 1
    end
end