
function A206_Skilldamage(realAtker,attacker,defUnit)
    local Lv = GetUnitAbilityLevel(realAtker, GetId('A206'))
    local atk = GetUnitState(realAtker, ConvertUnitState(0x12)) + GetUnitState(realAtker, ConvertUnitState(0x13))
    if(1 == Lv) then
        damage = 800 + atk
    elseif (2 == Lv) then
        damage = 900 + atk
    elseif (3 == Lv) then
        damage = 1000 + atk
    elseif (4 == Lv) then
        damage = 1100 + atk
    elseif (5 == Lv) then
        damage = 1200 + atk
    elseif (6 == Lv) then
        damage = 1300 + atk
    else
        return
    end
    SetUnitPositionLoc(attacker, GetUnitLoc(realAtker))
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    SetRealDamagePoint( realAtker,0,250,loc_x,loc_y,damage )
    Item_Attack_Action(realAtker, defUnit)
    local Armor = GetUnitState(defUnit, ConvertUnitState(0x20))
    if(Armor > 0)then
        SetUnitState( defUnit, ConvertUnitState(0x20), Armor - 1 )
    end

end

function A206_Action(unit)
    local point = GetUnitLoc(unit)
    local index = GetUnitUserData(unit)
    local tempname = "q051"
    if(GetUnitTypeId(unit) == GetId('G104')) then
        tempname = "q093"
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit),point,0,'T044',1, 16,tempname)
    SetUnitUserData(temp, index)
    --有神杖的话风暴之眼攻击间隔是0.3
    if(Has_A_Item(unit)) then
        SetUnitState(temp, ConvertUnitState(0x25), 0.3)
    end
end
