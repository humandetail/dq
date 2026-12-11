local japi = require "jass.japi"
A259_judge = {}
local A259_Timers = {}
local A259_lightning1 = {}
local A259_lightning2 = {}
local A259_lightning3 = {}
local A259_lightning4 = {}
local A259_unittype = {}

local function A259_Skill_Point(point, unit)
    local loc_x = GetLocationX(point)
    local loc_y = GetLocationY(point)
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 150, null)
    local defUnit
    local life = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
    local level = GetUnitAbilityLevel(unit, GetId('A259'))
    local damage = (life * 0.08 + 300 * level) * 0.1
    local enemy = (3 + level * 0.5 + math.modf(life/10000)) / 100
    if(enemy > 0.10)then
        enemy = 0.10
    end
    local nowEnemy = 0
    for _ in _loop_() do
        defUnit = FirstOfGroup(unitG)
        if (nil == defUnit) then break end
        GroupRemoveUnit(unitG, defUnit)
        if (0 < GetUnitState(defUnit,UNIT_STATE_LIFE) and IsUnitOwnedByPlayer(defUnit, Player(11))) then
            nowEnemy = enemy
            if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
                nowEnemy = nowEnemy * 0.1
            end
            SetRealDamage(unit,defUnit,damage + GetUnitState(defUnit,UNIT_STATE_LIFE) * nowEnemy * 0.2)
            if(GetUnitTypeId(unit) == GetId('G089')) then
                CreateEffByUnit("Abilities\\Weapons\\ZigguratFrostMissile\\ZigguratFrostMissile.mdl", defUnit, "origin", 1,1)
            else
                CreateEffByUnit("Abilities\\Spells\\Other\\BreathOfFire\\BreathOfFireDamage.mdl", defUnit, "origin", 1,1)
            end
            
            --Abilities\\Weapons\\FrostWyrmMissile\\FrostWyrmMissile.mdl
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)  
end

local function A259_Skill()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A259_Timers)
    local unit = Tower_ALL[index]
    if(nil == unit or GetUnitState(unit, UNIT_STATE_LIFE) <= GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.1) then
        A259_Skill_Clear(unit,index)
        return
    end
    SetUnitState( unit, UNIT_STATE_LIFE, GetUnitState(unit, UNIT_STATE_LIFE) - GetUnitState(unit, UNIT_STATE_MAX_LIFE) * 0.01)
    local angle = GetUnitFacing(unit)
    local loc_x
    local loc_y
    local point
    for i = 1, 8, 1 do
        loc_x = GetUnitX(unit) + i * 180 * Cos(math.rad(angle))
        loc_y = GetUnitY(unit) + i * 180 * Sin(math.rad(angle))
        point = Location(loc_x,loc_y)
        A259_Skill_Point(point, unit)
    end
    --AddSpecialEffectTarget("T1159.mdx", unit, "origin")
    local lightning1 = A259_lightning1[index]
    local lightning2 = A259_lightning2[index]
    local lightning3 = A259_lightning3[index]
    local lightning4 = A259_lightning4[index]
    local position1 = GetUnitX(unit) + 1440 * Cos(math.rad(angle))
    local position2 = GetUnitY(unit) + 1440 * Sin(math.rad(angle))
    local position = Location(GetUnitX(unit) + 1400 * Cos(math.rad(angle)),GetUnitY(unit) + 1400 * Sin(math.rad(angle)))
    local position3 = GetUnitX(unit) + 60 * Cos(math.rad(angle))
    local position4 = GetUnitY(unit) + 60 * Sin(math.rad(angle))
    MoveLightningEx( lightning1, false, position3, position4, 200, position1, position2, 0 )
    MoveLightningEx( lightning2, false, position3, position4, 200, position1, position2, 0 )
    MoveLightningEx( lightning3, false, position3, position4, 200, position1, position2, 0 )
    MoveLightningEx( lightning4, false, position3, position4, 200, position1, position2, 0 )
    if(GetUnitTypeId(unit) == GetId('G089')) then
        local eff = CreateEffAtLoc("T1212.mdx", position, 0.1, 2)
        japi.EXSetEffectZ(eff,-150)
    else
        CreateEffAtLoc("fireraytarget.mdx", position, 0.1, 1.5)
    end
end

function A259_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    local timer = A259_Timers[index]
    if(nil ~= timer) then
        A259_Skill_Clear(unit,index)
    end
    local angle = AngleBetweenPoints(GetUnitLoc(unit),skillTarLoc)
    SetUnitFacing(unit,math.floor(angle))
    SetUnitTurnSpeed(unit,0.03)
    SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) - 1200 )
    SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) - 1100)
    --为了避免换皮肤之后攻击距离再加一次，存一下type
    local unittype = GetUnitTypeId(unit)
    A259_unittype[index] = unittype

    local LightningColor = "AFOD"
    if(GetUnitTypeId(unit) == GetId('G089')) then
        LightningColor = "CHIM"
    end

    local lightning1 = AddLightningLoc( LightningColor, GetUnitLoc(unit), GetUnitLoc(unit) )
    local lightning2 = AddLightningLoc( LightningColor, GetUnitLoc(unit), GetUnitLoc(unit) )
    local lightning3 = AddLightningLoc( LightningColor, GetUnitLoc(unit), GetUnitLoc(unit) )
    local lightning4 = AddLightningLoc( LightningColor, GetUnitLoc(unit), GetUnitLoc(unit) )
    A259_lightning1[index] = lightning1
    A259_lightning2[index] = lightning2
    A259_lightning3[index] = lightning3
    A259_lightning4[index] = lightning4

    timer = CreateTimer()
    TimerStart(timer, 0.1, true, A259_Skill)
    A259_Timers[index] = timer
    if(nil == A259_judge[index])then
        A259_judge[index] = 0
    end
    UnitAddAbility(unit,GetId("A261"))
    UnitMakeAbilityPermanent( unit, true, GetId("A261") )
end

function A259_Skill_Clear(unit,index)
    local timer = A259_Timers[index]
    if(nil ~= timer) then
       DestroyTimer(timer)
    end
    --为了避免换皮肤之后攻击距离再加一次的判断
    if(GetUnitTypeId(unit) == A259_unittype[index])then
        SetUnitTurnSpeed(unit,3)
        SetUnitState( unit, ConvertUnitState(0x16), GetUnitState(unit, ConvertUnitState(0x16)) + 1200 )
        SetUnitAcquireRange(unit, GetUnitAcquireRange(unit) + 1100)
        A259_unittype[index] = nil
    end
    UnitRemoveAbility( unit, GetId("A261"))

    local lightning1 = A259_lightning1[index]
    local lightning2 = A259_lightning2[index]
    local lightning3 = A259_lightning3[index]
    local lightning4 = A259_lightning4[index]
    DestroyLightning( lightning1 )
    DestroyLightning( lightning2 )
    DestroyLightning( lightning3 )
    DestroyLightning( lightning4 )
    A259_lightning1[index] = nil
    A259_lightning2[index] = nil
    A259_lightning3[index] = nil
    A259_lightning4[index] = nil

    A259_Timers[index] = nil
    A259_judge[index] = nil
end