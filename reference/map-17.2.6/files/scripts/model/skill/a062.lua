local japi = require "jass.japi"
local skinType
function A062_Action( )
    local attacker = GetEventDamageSource()
    local defUnit = GetTriggerUnit()
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)
    local unitG = CreateGroup()
    local level = GetUnitAbilityLevel(attacker, GetId('A062'))
    if(level == 0)then
        level = GetUnitAbilityLevel(attacker, GetId('A121'))
    end
    local flag = 0.3 + level * 0.1
    local range = 520	
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, range, null)
    local unit
    local effLoc
    local moneyFlag
    local damage = japi.GetEventDamage(0)
    if(GetUnitTypeId(attacker) == GetId('G049'))
    then
        skinType = 1    --百鬼夜行
    else
        skinType = 0
    end
    local effName = "Abilities\\Spells\\Other\\Cleave\\CleaveDamageTarget.mdl"
    if(skinType == 1)
    then
        --DisplayTextToForce(GetPlayersAll(), "111")
        effName = "SvenFenLie.MDX"
        effLoc = GetUnitLoc(defUnit)
        local angle = AngleBetweenPoints(GetUnitLoc(attacker),GetUnitLoc(defUnit))
        local eff = CreateEffAtLoc(effName, effLoc, 1,2)
        japi.EXEffectMatRotateZ( eff,angle)
        japi.EXSetEffectSpeed(eff,0.5)
    end
   -- SvenFenLie.MDX
    if(IsUnitIllusion(attacker)) then
        flag = flag * 0.4
    end
    for _ in _loop_() do
        unit = FirstOfGroup(unitG) 
        if (nil == unit) then break end
        GroupRemoveUnit(unitG, unit)
        if(IsUnitOwnedByPlayer(unit, Player(11)) and unit ~= defUnit and 0 < GetUnitState(unit, UNIT_STATE_LIFE)) then
            moneyFlag = 1
            if(GetUnitTypeId(unit) == GetId('m999') or GetUnitTypeId(unit) == GetId('m998')) then
                moneyFlag = 0.2
            end
            SetRealDamage(attacker, unit, damage * flag * moneyFlag)
            if(skinType == 0)
            then
                effLoc = GetUnitLoc(unit)
                CreateEffAtLoc(effName, effLoc, 0.5)
                RemoveLocation(effLoc)
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
end