local japi = require "jass.japi"

function A117_Action(unit,defUnit)
    local index = IsInTable(unit, Tower_ALL)
    --创建一个单元组
    local point = GetUnitLoc(defUnit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T119', 1, 1)
    -- DisplayTextToForce(GetPlayersAll(), "j")
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "slow", defUnit )
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G103')) then
            CreateEffByUnit("Hero_SacredWarrior_N2S_F_Slow.mdx", defUnit, "overhead", 1)
        else
            CreateEffByUnit("lifebreak.mdx", defUnit, "overhead", 1)
        end
    end
    local level = GetUnitAbilityLevel(unit, GetId('A117'))
    local maxDef = 0
    local unitDamge = 0
    if(level == 6)
    then
        maxDef = 0.4
        unitDamge = 0.3
    elseif(level == 5)
    then
        maxDef = 0.35
        unitDamge = 0.35
    elseif(level == 4)
    then
         maxDef = 0.3
         unitDamge = 0.4
    elseif(level == 3)
    then
        maxDef = 0.25
        unitDamge = 0.45
    elseif(level == 2)
    then
        maxDef = 0.2
        unitDamge = 0.5
    else
        maxDef = 0.15
        unitDamge = 0.55
    end

    local defDamge = math.floor(GetUnitState(unit, UNIT_STATE_MAX_LIFE)/1000) + 0.1
    if(defDamge >= maxDef)
    then
        defDamge = maxDef
    end

    --神灵A杖
    if(Has_A_Item(unit)) then
        defDamge = defDamge + 0.2
        unitDamge = unitDamge + 0.2
    end

    if(GetUnitTypeId(defUnit) == GetId('mBOS') or 2 == Game_Mode or IsShopBoss(defUnit))
    then
        defDamge = defDamge * 0.1
    end

    SetUnitState(unit, UNIT_STATE_LIFE,GetUnitState(unit, UNIT_STATE_LIFE)*(1 - unitDamge))
    SetMagicDamage( unit, defUnit, GetUnitState(defUnit, UNIT_STATE_LIFE)*defDamge )
end