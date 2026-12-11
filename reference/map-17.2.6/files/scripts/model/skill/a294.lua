local function SetTempAttr(unit,temp,iceLv,fireLv,skinType)
    --熔炉精灵的生存时间
    UnitApplyTimedLife(temp, GetId("B233"), 7 + iceLv * 2)
    --熔炉精灵的射程
    SetUnitState( temp, ConvertUnitState(0x16), 500 + iceLv * 100)
    --熔炉精灵的攻击力
    SetUnitState( temp, ConvertUnitState(0x12), 100 + fireLv * 100)
    --熔炉精灵的攻击速度
    SetUnitState( temp, ConvertUnitState(0x51), 1 + fireLv * 0.25)
    --熔炉精灵关于召唤者的自定义值
    UnitBeComeEventHandler(unit, temp)

    --皮肤给个召唤特效
    if 1 == skinType then
        CreateEffAtLoc("Hero_Invoker_N3S_F_Effect.mdx", GetUnitLoc(temp), 1, 1) 
    end
end

function A294_Action(unit)
    local index = GetUnitUserData(unit)
 
    local skinType
    local iceLv
    local thunderLv
    local fireLv
    skinType,iceLv,thunderLv,fireLv = GetBallLvToUnit(unit)

    local tempname = 'b221'
    if 1 == skinType then
        tempname = 'b222'
    end
    --召唤熔炉精灵
    local temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetUnitX(unit) + 100,GetUnitY(unit) + 100, GetUnitFacing(unit))
    SetTempAttr(unit,temp,iceLv,fireLv,skinType)
    temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetUnitX(unit) + 100,GetUnitY(unit) - 100, GetUnitFacing(unit))
    SetTempAttr(unit,temp,iceLv,fireLv,skinType)
    if Has_A_Item(unit) then
        temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetUnitX(unit) - 100,GetUnitY(unit), GetUnitFacing(unit))
        SetTempAttr(unit,temp,iceLv,fireLv,skinType)
--[[         temp = CreateUnit( GetOwningPlayer(unit), GetId(tempname), GetUnitX(unit) - 100,GetUnitY(unit) - 100, GetUnitFacing(unit))
        SetTempAttr(unit,temp,iceLv,fireLv,skinType) ]]
    end
end