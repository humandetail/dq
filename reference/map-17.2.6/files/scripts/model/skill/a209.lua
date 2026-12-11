local WuYi_SiWangShouWei1 = {}
local WuYi_SiWangShouWei2 = {}


function A209_Action(tempUnit,index)
    SetUnitUserData(tempUnit, index)
    local unit = Tower_ALL[index]
    if(nil == WuYi_SiWangShouWei1[index])then
        WuYi_SiWangShouWei1[index] = tempUnit
    else
        WuYi_SiWangShouWei2[index] = tempUnit
    end
    --SetUnitState(tempUnit,ConvertUnitState(0x25),GetUnitState(unit,ConvertUnitState(0x25)) / 2)
    --SetUnitState(tempUnit,ConvertUnitState(0x51),GetUnitState(unit,ConvertUnitState(0x51)) * 2)
    if(Has_A_Item(unit)) then
        UnitAddAbility(tempUnit,GetId('N731'))
    end
end

function A209_End(unit)
    local index = GetUnitUserData(unit)
    if nil ~= WuYi_SiWangShouWei1[index] then
        DropAllItemUnit(WuYi_SiWangShouWei1[index])
        WuYi_SiWangShouWei1[index] = nil
    end
    if nil ~= WuYi_SiWangShouWei2[index] then
        DropAllItemUnit(WuYi_SiWangShouWei2[index])
        WuYi_SiWangShouWei2[index] = nil
    end
end

--判断是否死亡守卫
function A209_DeathGuard( unit )
    if(GetUnitTypeId(unit) == GetId('b156') or GetUnitTypeId(unit) == GetId('b157') or GetUnitTypeId(unit) == GetId('b158') or GetUnitTypeId(unit) == GetId('b159') or GetUnitTypeId(unit) == GetId('b160') or GetUnitTypeId(unit) == GetId('b161')) then
        return true
    end
    return false
end

--死亡守卫每次攻击造成周围额外法术伤害
function A209_danamge(unit,defUnit)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local level = GetUnitAbilityLevel(unit, GetId('A209'))
    local damage = 0
    local HeroInt = GetHeroInt(unit, true)
    if(1 == level) then
        damage = HeroInt * 0.5
    elseif (2 == level) then
        damage = HeroInt * 0.8
    elseif (3 == level) then
        damage = HeroInt * 1.1
    elseif (4 == level) then
        damage = HeroInt * 1.4
    elseif (5 == level) then
        damage = HeroInt * 1.7
    elseif (6 == level) then
        damage = HeroInt * 2
    end
    if(0 == damage) then
        return
    end
    SetMagicDamagePoint( unit,0,200,loc_x,loc_y,damage )
end