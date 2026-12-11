local A354_effArr = {}

local function A354_timeOver(attacker, num)
    if nil == attacker or nil == num then return end
    SetUnitState( attacker, ConvertUnitState(0x51), GetUnitState( attacker, ConvertUnitState(0x51) ) - num )
end

local function A354_effOver(index)
    A354_effArr[index] = 0
end

function A354_Atk(attacker)
    local index = GetUnitUserData(attacker)
    local num = GetUnitAbilityLevel(attacker, GetId('A354')) * 0.02 + 0.08
    SetUnitState( attacker, ConvertUnitState(0x51), GetUnitState( attacker, ConvertUnitState(0x51)) + num )
    delayTimeRunFunc( A354_timeOver, 4, {attacker, num})
    if 1 ~= A354_effArr[index] then
        CreateEffByUnit("Abilities\\Spells\\Orc\\Bloodlust\\BloodlustSpecial.mdl", attacker, "hand left", 4)
        CreateEffByUnit("Abilities\\Spells\\Orc\\Bloodlust\\BloodlustSpecial.mdl", attacker, "hand right", 4)
        A354_effArr[index] = 1
        delayTimeRunFunc( A354_effOver, 4, {index})
    end
end