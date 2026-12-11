
local A223_wave_X = {}
local A223_wave_Y = {}
--次数
local A223_Number = {}
--马甲
local A223_wave = {}
--计时器
local A223_Timer = {}

function A223_Clear(index)
    local timer = A223_Timer[index]
    DestroyTimer(timer)
    A223_wave_X[index] = nil
    A223_wave_Y[index] = nil
    A223_Timer[index] = nil
    A223_Number[index] = nil
    A223_wave[index] = nil
end

function A223_wave_start()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer,A223_Timer)
    local number = A223_Number[index]
    local wave = A223_wave[index]
    if( 12 < number) then
        A223_Clear(index)
        return
    end
    A223_Number[index] = number + 1
    local wave_x = GetUnitX(wave) + 2 * A223_wave_X[index]
    local wave_y = GetUnitY(wave) + 2 * A223_wave_Y[index]
    A223_SetLoc(wave,wave_x,wave_y)
    local pointNext = Location(wave_x,wave_y)
    if GetUnitTypeId(wave) == GetId('q058') then
        CreateEffAtLoc("blackhole.mdx",pointNext, 0.1,1)
    else
        CreateEffAtLoc("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl",pointNext, 0.1, 0.1)
    end
end

function A223_SetLoc(wave,wave_X,wave_Y)
    SetUnitX(wave,wave_X)
    SetUnitY(wave,wave_Y)
    -- CreateEffAtLoc("Objects\\Spawnmodels\\Naga\\NagaDeath\\NagaDeath.mdl", GetUnitLoc(wave), 0.1, 0.1)
    -- DisplayTextToForce(GetPlayersAll(), "1111")

end

function A223_Action(unit,skillTarLoc)
    local index = GetUnitUserData(unit)
    --设置单位所在点
    local unit_point =  GetUnitLoc(unit)
    --设置单位点到目标点的角度&设置英雄面向角度
    local angle = AngleBetweenPoints(unit_point,skillTarLoc)
    SetUnitFacing ( unit, math.floor(angle)) 
    local wave_disparity_X = Cos(math.rad(angle)) * 40
    local wave_disparity_Y = Sin(math.rad(angle)) * 40
    --创建马甲
    local majiaId = "q055"
    if GetUnitTypeId(unit) == GetId('G075') then
        majiaId = "q058"
    end
    local wave = CreateUnit(GetOwningPlayer(unit), GetId(majiaId), GetUnitX(unit), GetUnitY(unit), (AngleBetweenPoints(unit_point,skillTarLoc)))
    UnitApplyTimedLife(wave, GetId("BHwe"), 0.1)

    local timer = CreateTimer()
    A223_Number[index] = 1
    A223_Timer[index] = timer
    --马甲
    A223_wave[index] = wave
    A223_wave_X[index] = wave_disparity_X
    A223_wave_Y[index] = wave_disparity_Y
    --启动计时器
    TimerStart(timer, 0.06, true, A223_wave_start)

    local skillLv = GetUnitAbilityLevel(unit, GetId('A223'))
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, "T297", skillLv, 1,"q057")
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc)
end

function A223_Damage (realAtker, defUnit)
    local atk = GetUnitState(realAtker, ConvertUnitState(0x12)) + GetUnitState(realAtker, ConvertUnitState(0x13))
    Item_Attack_Action(realAtker, defUnit)
   -- DisplayTextToForce(GetPlayersAll(), atk)
    SetPhyDamage( realAtker, defUnit, atk )
end
