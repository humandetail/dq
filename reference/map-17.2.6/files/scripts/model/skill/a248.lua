
function A248_Action(unit)
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    if(GetUnitTypeId(unit) == GetId('G088')) then
        UnitAddAbility(unit, GetId("T424"))
        UnitMakeAbilityPermanent(unit, true, GetId("T424"))
    else
        UnitAddAbility(unit, GetId("T416"))
        UnitMakeAbilityPermanent(unit, true, GetId("T416"))
    end
end

function A248_damage(unit,defunit)
    local index = GetUnitUserData(unit)
    UnitRemoveAbility( unit, GetId('T424'))
    UnitRemoveAbility( unit, GetId('T416'))
    local loc_x = GetUnitX(defunit)
    local loc_y = GetUnitY(defunit)
    local point = GetUnitLoc(defunit)
    local damage = 0
    local level = GetUnitAbilityLevel(unit, GetId('A248'))
    local HeroInt = GetHeroInt(unit, true)
    local HeroAgi = GetHeroAgi(unit, true)
    local HeroStr = GetHeroStr(unit, true)
    local HeroAllShuXing = HeroInt + HeroAgi + HeroStr
    local HeroNowMana = GetUnitState(unit, UNIT_STATE_MANA)
    if(1 == level)then
        damage = HeroAllShuXing*1  + 0.05*HeroNowMana + 100
    elseif(2 == level)then
        damage = HeroAllShuXing*2  + 0.10*HeroNowMana + 200
    elseif(3 == level)then
        damage = HeroAllShuXing*3  + 0.15*HeroNowMana + 300
    elseif(4 == level)then
        damage = HeroAllShuXing*4  + 0.20*HeroNowMana + 400
    elseif(5 == level)then
        damage = HeroAllShuXing*5  + 0.25*HeroNowMana + 500
    elseif(6 == level)then
        damage = HeroAllShuXing*6  + 0.30*HeroNowMana + 600
    end
    damage = R2I(damage)
   -- DisplayTextToForce(GetPlayersAll(), damage)
    SetMagicDamagePoint( unit,0,350,loc_x,loc_y,damage )
    local temp
    local enemy
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 350, null)
    for _ in _loop_() do
        enemy = FirstOfGroup(unitG)
        if (nil == enemy) then break end
        GroupRemoveUnit(unitG, enemy)
        if (0 < GetUnitState(enemy,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(enemy, Player(11))) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), position, 0, 'T417', 1, 2)
            SetUnitUserData(temp, index)
            IssueTargetOrder(temp, "slow", enemy)
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G088')) then
        CreateEffAtLoc("Hero_STormSpirit_N2S_V_Target_1.mdx", point, 0.1, 1)
    else
        CreateEffAtLoc("Abilities\\Spells\\Human\\Thunderclap\\ThunderClapCaster.mdl", point, 1, 1)
    end
end