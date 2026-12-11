local A369_ChangeX = {}
local A369_ChangeY = {}
local A369_ChangeZ = {}
local A369_FlyNum = {}
local A369_TempTimer = {}
local A369_EffTemp = {}

local function A369_DamageUnit(unit, skillTarLoc)

    local index   =  GetUnitUserData(unit)
    local skillLv =  GetUnitAbilityLevel(unit, GetId('A369'))
    local loc_x   =  GetLocationX(skillTarLoc)
    local loc_y   =  GetLocationY(skillTarLoc)
    local unitG   =  CreateGroup()

    local mon
    local temp = CreateTempAndSetAbilityLv( GetOwningPlayer(unit), skillTarLoc, 0, "T340", skillLv, 1, 'q200' )
    --马甲造成伤害才会使用到
    SetUnitUserData(temp, index)
    UnitAddAbility(temp, GetId("T341"))
    IssueImmediateOrder( temp, "stomp" )

    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    for _ in _loop_() do
        --使用单元组的第一个
        mon = FirstOfGroup(unitG)
        --不满足条件就没了
        if (nil == mon) then break end
        --已经用完的移出单元组
         GroupRemoveUnit(unitG, mon)
        --IsUnitOwnedByPlayer鉴定True则是敌人 反之则是友军 且不是目标
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then
            IssueTargetOrder( temp, "shadowstrike", mon )
        end
    end
    --清空和删掉单元组
    GroupClear(unitG)
    DestroyGroup(unitG)  


end


local function A369_LoopFly()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A369_TempTimer)
    local temp = A369_EffTemp[index]
    local changeX = A369_ChangeX[index]
    local changeY = A369_ChangeY[index]
    local changeZ = A369_ChangeZ[index]
    local flyNum  = A369_FlyNum[index]
    local Gaodu = GetUnitFlyHeight(temp) - changeZ
    if Gaodu < 0 then
        Gaodu = 0
    end
    SetUnitFlyHeight( temp, Gaodu, 0.00 )
    local x1 = GetUnitX(temp)
    local y1 = GetUnitY(temp)
    local x2 = x1 + changeX 
    local y2 = y1 + changeY

    SetUnitX( temp, x2) 
    SetUnitY( temp, y2) 
    flyNum = flyNum - 1 
    A369_FlyNum[index] = flyNum
    if 0 >= flyNum then
        --大数组直接获取单位
        local unit = Tower_ALL[index]
        A369_DamageUnit(unit, GetUnitLoc(temp))
        KillUnit(temp)
        DestroyTimer(timer)
        A369_TempTimer[index] = nil
        A369_EffTemp[index] = nil
        A369_ChangeX[index] = nil
        A369_ChangeY[index] = nil
        A369_ChangeZ[index] = nil 
        A369_FlyNum[index] = nil
    end
end

--烈焰冲击
function A369_Action(unit, skillTarLoc)

    local index = GetUnitUserData(unit)
    local timer = A369_TempTimer[index]
    if nil ~= timer then
        return
    end
    local point = GetUnitLoc(unit)
    --两点间方向 ~点," 到 ",~点," 的角度"
    local jiaoDu = AngleBetweenPoints(point,skillTarLoc)
    --两点间距 ~点," 和 ",~点," 之间的距离"
    local maxJuLi = DistanceBetweenPoints(point,skillTarLoc)
    --特效马甲
    local temp = CreateUnit(GetOwningPlayer(unit), GetId("q141"), GetUnitX(unit), GetUnitY(unit), jiaoDu)

    local flyNum = math.floor(maxJuLi/30 + 0.5)
    --math.ceil（向上取整）
    local timeOneFly = 0.02
    local changeX = 30 * Cos(math.rad(jiaoDu))
    local changeY = 30 * Sin(math.rad(jiaoDu))
    --SD
    local changeZ = GetUnitFlyHeight(temp)/flyNum
    timer = CreateTimer()
    TimerStart(timer, timeOneFly, true, A369_LoopFly)
    A369_TempTimer[index] = timer
    A369_EffTemp[index] = temp
    A369_ChangeX[index] = changeX
    A369_ChangeY[index] = changeY
    A369_ChangeZ[index] = changeZ 
    A369_FlyNum[index]  = flyNum
end