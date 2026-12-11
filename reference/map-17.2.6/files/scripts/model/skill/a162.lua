local japi = require 'jass.japi'
local A162_Damage_Count = {}
-- local A162_Eff = {}

function A162_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    A162_Damage_Count[index] = 1.1
    local point = GetUnitLoc(unit)
    local angle = AngleBetweenPoints(point,skillTarLoc)
    local tempName = 'T172'
    if(GetUnitTypeId(unit) == GetId('G072')) then
        tempName = 'T260'
    end
    -- if(true == TxShow and GetUnitTypeId(unit) == GetId('G072')) then
    --     CreateEffByUnit("qiangliji2.mdx", unit, "origin", 1)
    -- end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, tempName, 1, 1 ,"q033")
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
    local loc_x
    local loc_y
    local pointNext
    for i = 1, 16, 1 do
        loc_x = GetUnitX(unit) + i * 120 * Cos(math.rad(angle))
        loc_y = GetUnitY(unit) + i * 120 * Sin(math.rad(angle))
        pointNext = Location(loc_x,loc_y)
        -- --创建恐怖嚎叫的马甲
        CreateEffAtLoc("tornado.mdx", pointNext, 1.5,1.5) 
        -- DisplayTextToAll("Damage开始",10)
    end
end

function A162_Damage(unit,defUnit)
    japi.EXSetEventDamage(0)
    local index = IsInTable(unit, Tower_ALL)
    local point = GetUnitLoc(defUnit)
    local damage_num = A162_Damage_Count[index]
    if(nil == damage_num) then
        damage_num = 1.1
    end
    damage_num = damage_num - 0.1
    if(damage_num < 0.4) then
        damage_num = 0.4
    end
    A162_Damage_Count[index] = damage_num
    local skillLv = GetUnitAbilityLevel(unit, GetId('A162'))
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local atkSpeed = GetUnitState(unit, ConvertUnitState(0x51))
    if( 3 < atkSpeed)then
        atkSpeed = 3
    end
    local damage = atk * atkSpeed * damage_num * (12 + skillLv * 2)
    SetMagicDamage( unit, defUnit, damage )
    -- DisplayTextToForce(GetPlayersAll(), "atkSpeed  "..atkSpeed)
end