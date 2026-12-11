
local function createUnit( id, loc, deathUnit, index )
    local temp = CreateUnitAtLoc(Player(11), GetId(id), loc, 0)
    SetUnitUserData(temp, GetUnitUserData(deathUnit))
    MonKeepMove(temp)
    RemoveGuardPosition(temp)
    --UnitApplyTimedLife(temp, GetId("BHwe"), 30)
    CreateDamageTrig(temp, index)
    --[[ SetUnitState( temp, UNIT_STATE_MAX_LIFE, GetUnitState(deathUnit, UNIT_STATE_MAX_LIFE) * 0.3 )
    SetUnitState( temp, UNIT_STATE_LIFE,     GetUnitState(temp, UNIT_STATE_MAX_LIFE) )
    SetUnitState( temp, ConvertUnitState(0x20), GetUnitState( temp, ConvertUnitState(0x20)) + GetUnitState( deathUnit, ConvertUnitState(0x20)) / 2) ]]
end



function N586_Dead_Action(deathUnit)
    local loc = GetUnitLoc(deathUnit)
    CreateEffAtLoc("Abilities\\Spells\\NightElf\\CorrosiveBreath\\ChimaeraAcidTargetArt.mdl", loc, 1, 2) 
    local index = -1
    if(-1 ~= IsInTable(deathUnit, Mon_Mode1_0)) then
        index = 0
    elseif(-1 ~= IsInTable(deathUnit, Mon_Mode1_1)) then
        index = 1
    elseif(-1 ~= IsInTable(deathUnit, Mon_Mode1_2)) then
        index = 2
    elseif(-1 ~= IsInTable(deathUnit, Mon_Mode1_3)) then
        index = 3
    end
    local monName = 'cd05'

    for i = 1, 3, 1 do
        createUnit(monName, loc, deathUnit, index) 
    end
end
