local A374_Mon_Arr = {}
local A374_Mon_Life = {}

local function clean_Mon_Arr(index)
    for i, mon in pairs(A374_Mon_Arr[index]) do
        if  0 < GetUnitState(mon, UNIT_STATE_LIFE) and GetUnitTypeId(mon) ~= GetId('m999') and GetUnitTypeId(mon) ~= GetId('m998') then
            SetUnitState( mon, UNIT_STATE_MAX_LIFE, GetUnitState(mon, UNIT_STATE_MAX_LIFE) + A374_Mon_Life[index][i] )
            SetUnitState( mon, UNIT_STATE_LIFE, GetUnitState(mon, UNIT_STATE_LIFE) + A374_Mon_Life[index][i])
        end
    end
    A374_Mon_Arr[index] = nil
    A374_Mon_Life[index] = nil
end


local function A374_End(index)
    if nil ~= A374_Mon_Arr[index] and nil ~= A374_Mon_Life[index] then
        clean_Mon_Arr(index)
    end
end

function A374_Action(unit,skillID)

    local index = GetUnitUserData(unit)
    local loc_x = GetUnitX(unit)
    local loc_y = GetUnitY(unit)

    local skillLv = GetUnitAbilityLevel(unit, skillID)
    local damage = skillLv * 400 + 800
    local mon
    local Sub_Life
    if nil ~= A374_Mon_Arr[index] or nil ~= A374_Mon_Life[index] then
        clean_Mon_Arr(index)
    end

    if nil == A374_Mon_Arr[index] or nil == A374_Mon_Life[index] then
        A374_Mon_Arr[index] = {}
        A374_Mon_Life[index] = {}
    end
    
    local unitG = CreateGroup()
    --创建特效绑定在英雄点
    --CreateEffByUnit("A374_SWXF.mdl", unit, "chest", time,scale)
    if(GetUnitTypeId(unit) == GetId('G332')) then
        CreateEffAtLoc("Hero_Timbersaw_N1S_D_Caster.mdx", GetUnitLoc(unit), 0.1, 1.4)
    else
        CreateEffAtLoc("A374_SWXF.mdl", GetUnitLoc(unit), 0.1, 1.5)
    end

    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 800, null)
    for _ in _loop_() do
        mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then  
            CreateEffByUnit("Abilities\\Spells\\Other\\Stampede\\StampedeMissileDeath.mdl", mon, "chest", 1)
            
            Sub_Life = math.floor(GetUnitState(mon, UNIT_STATE_MAX_LIFE) * 0.2)
            if(GetUnitTypeId(mon) ~= GetId('m999') and GetUnitTypeId(mon) ~= GetId('m998')) then
                SetUnitState( mon, UNIT_STATE_MAX_LIFE, GetUnitState(mon, UNIT_STATE_MAX_LIFE) - Sub_Life )
            end
            AddArrAny(A374_Mon_Arr[index], mon)
            AddArrAny(A374_Mon_Life[index], Sub_Life)
        end
        A380_Kill_Tree(unit, mon)
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    SetPhyDamagePoint(unit, 0, 800, loc_x, loc_y, damage)    
    delayTimeRunFunc( A374_End, 2, {index})
end