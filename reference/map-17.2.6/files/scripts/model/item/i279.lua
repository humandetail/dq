local i279_Sign = {}
local function i279_Action(unit,skillTarLoc)
    local point = GetUnitLoc(unit)
    local index = GetUnitUserData(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T210', 1, 1 )
    SetUnitUserData(temp, index)  
    IssuePointOrderLoc( temp, "breathoffire", skillTarLoc )
    -- 在目标头上拉屎
--[[     if(true == TxShow) then
        local angle = AngleBetweenPoints(point,skillTarLoc)
        local eff = CreateEffAtLoc("T1567.MDX", point,2,0.45)
        japi.EXEffectMatRotateZ( eff,angle)
    end ]]
end

function i279_AddSign(unit)
    local index = GetUnitUserData(unit)
    if(nil == i279_Sign[index] or 0 == i279_Sign[index]) then
        i279_Sign[index] = 1
    elseif(1 <= i279_Sign[index]) then
        local unitG = CreateGroup()
        local loc_x = GetUnitX(unit)
        local loc_y = GetUnitY(unit)
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 600, null)
        tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            i279_Sign[index] = 0
            targetLoc = GetUnitLoc(tarGetUnit)
            i279_Action(unit,targetLoc)
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
    else
        i279_Sign[index] = i279_Sign[index] + 1
    end
end