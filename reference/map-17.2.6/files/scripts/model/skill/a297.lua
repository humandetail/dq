local function A297_CraeteTemp(palyer,unit,tempLoc,angle,tempname,templevel,iceLv,fireLv,index)
    --召唤冰山
    local temp = CreateUnit(palyer, GetId(tempname), GetLocationX(tempLoc), GetLocationY(tempLoc),angle)
    --冰山的存在时间
    local durTime = 5 + iceLv
    UnitApplyTimedLife(temp, GetId("BHwe"), durTime)
    --冰山关于召唤者的自定义值
    SetUnitUserData(temp, index)
    --冰山的减速光环技能
    UnitAddAbility(temp, GetId(templevel))
    UnitMakeAbilityPermanent( temp, true, GetId(templevel) )
    SetUnitAbilityLevel(temp, GetId(templevel),iceLv)
    --冰山的伤害光环技能
    UnitAddAbility(temp, GetId('T480'))
    UnitMakeAbilityPermanent( temp, true, GetId('T480') )
    SetUnitAbilityLevel(temp, GetId('T480'),fireLv)
end

function A297_Action(unit)
    local index = GetUnitUserData(unit)

    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local tempname = 'q081'
    local templevel = "T479"
    if 1 == skinType then
        tempname = 'q090'
        templevel = "T486"
    end

    local palyer = GetOwningPlayer(unit)
    local angle = GetUnitFacing(unit)
    local tempLoc = PolarProjectionBJ(GetUnitLoc(unit), 250, angle)
    A297_CraeteTemp(palyer,unit,tempLoc,angle,tempname,templevel,iceLv,fireLv,index)

    local tempNum = 3
    if Has_A_Item(unit) then
        tempNum = 5
    end
    local AnyTempLoc 
    for i = 1, tempNum, 1 do
        AnyTempLoc = PolarProjectionBJ(tempLoc, i * 140, angle + 90)
        A297_CraeteTemp(palyer,unit,AnyTempLoc,angle,tempname,templevel,iceLv,fireLv,index)
        AnyTempLoc = PolarProjectionBJ(tempLoc, i * 140, angle - 90)
        A297_CraeteTemp(palyer,unit,AnyTempLoc,angle,tempname,templevel,iceLv,fireLv,index)
    end
end