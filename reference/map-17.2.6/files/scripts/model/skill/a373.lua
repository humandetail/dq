

local japi = require "jass.japi"
local A373_Arr = {}


local function A373_end(arr, unit, flage)
    if 0 == GetUnitTypeId(unit) or nil == unit or nil == arr then
        return
    end
    local atk = GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))
    local maxlife = GetUnitState( unit, UNIT_STATE_MAX_LIFE)
    local atkSpeed = GetUnitState(unit, ConvertUnitState(0x51))
    if nil ~= arr and nil ~= unit then
        for i,v in pairs(arr) do
            if(2 ~= Game_Mode) then
                japi.EXSetUnitMoveType( v, 0x01 )
            end 
  
            SetUnitState(v, ConvertUnitState(0x12), atk)
            SetUnitState(v, UNIT_STATE_MAX_LIFE, maxlife)
            SetUnitState(v, UNIT_STATE_LIFE, maxlife) 
            SetUnitState( v, ConvertUnitState(0x51), atkSpeed)  
            if 1 == flage then
                UnitRemoveAbility( v, GetId("R658"))  
                SetUnitAnimation( v, "alternate" )
            elseif 2 == flage then
                UnitRemoveAbility( v, GetId("R666"))  
                SetUnitAnimation( v, "alternate" )
            elseif 3 == flage then
                UnitRemoveAbility( v, GetId("R659"))  
                SetUnitAnimation( v, "attack" )   
            elseif 4 == flage then
                UnitRemoveAbility( v, GetId("R667"))  
                SetUnitAnimation( v, "attack" )   
            end
        end
    end
end


function A373_Action(unit, skillID)
    local flag = 0
    local index = GetUnitUserData(unit)
    CreateEffAtLoc("T1822.MDX", GetUnitLoc(unit), 1, 2)  
    if nil == A373_Arr[index] then
        A373_Arr[index] = 1
    end
    if 0 ==  A373_Arr[index] then
        A373_Arr[index] = 1
        if GetUnitAbilityLevel(unit, GetId('I424')) > 0 then 
            UnitRemoveAbility( unit, GetId("I424")) 
        end
        if nil ~= A372_TempArr[index] then
            for i,v in pairs(A372_TempArr[index]) do
                if skillID == GetId('A373') then
                    flag = 3
                    UnitAddAbility(v, GetId("R659"))
                elseif skillID == GetId('A388') then
                    flag = 4
                    UnitAddAbility(v, GetId("R667")) 
                end
                CreateEffAtLoc("T1822.MDX", GetUnitLoc(v), 1, 2)            
            end
            delayTimeRunFunc( A373_end, 0.1, {A372_TempArr[index], unit, flag})
        end

        return
    end
    A373_Arr[index] = 0
    local skillLv = GetUnitAbilityLevel(unit, skillID)
    UnitAddAbility(unit, GetId("I424"))
    SetUnitAbilityLevel(unit, GetId("I424"), skillLv)
    UnitMakeAbilityPermanent( unit, true, GetId("I424") )
    if nil ~= A372_TempArr[index] then
        for i,v in pairs(A372_TempArr[index]) do
            if skillID == GetId('A373') then
                flag = 1
                UnitAddAbility(v, GetId("R658"))
            elseif skillID == GetId('A388') then
                flag = 2
                UnitAddAbility(v, GetId("R666"))
            end
            CreateEffAtLoc("T1822.MDX", GetUnitLoc(v), 1, 2)            
        end
        delayTimeRunFunc( A373_end, 0.1, {A372_TempArr[index], unit, flag})
    end
end