local A165_Timers = {}
local A165_TarNumber = {}
local effName
function A165_Action(unit)
    local index = IsInTable(unit, Tower_ALL)
    local timer = A165_Timers[index]
    if(timer ~= nil) then
        A165_time_end(index)
    end
    timer = CreateTimer()

    local skillLv = GetUnitAbilityLevel(unit, GetId('A165'))
    local time = 10
    A165_Timers[index] = timer
    A165_TarNumber[index] = time
    TimerStart(timer, 1, true, A165_time_loop)
    UnitAddAbility(unit,GetId("T175"))
    SetUnitAbilityLevel(unit, GetId("T175"),skillLv)
    UnitMakeAbilityPermanent( unit, true, GetId("T175") )
    --特效本身原因 有点长
    local damage = GetHeroStr(unit, true) *(skillLv * 2 + 1)
    SetMagicDamagePoint( unit,0,500,GetUnitX(unit),GetUnitY(unit),damage )
    effName = "jiaotu.mdx"
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G061')) then
        effName = "GaoDa_JiaoTu.mdx"
        CreateEffByUnit(effName, unit, "origin", 10)
    else
        CreateEffByUnit(effName, unit, "origin", time - 5)
    end
    --CreateEffAtLoc("jiaotu.mdx", GetUnitLoc(unit),7,1)
    --DisplayTextToForce(GetPlayersAll(), "NMSL")
end

function A165_time_loop() 
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A165_Timers)
    local unit = Tower_ALL[index]
    --一个和力量值相关的伤害 数值暂定
    local skillLv = GetUnitAbilityLevel(unit, GetId('A165'))
    local damage = GetHeroStr(unit, true) * (skillLv * 2 + 2)
    SetMagicDamagePoint( unit,0,500,GetUnitX(unit),GetUnitY(unit),damage )
    --DisplayTextToForce(GetPlayersAll(), A165_TarNumber[index])
    A165_TarNumber[index] = A165_TarNumber[index] - 1
    if(A165_TarNumber[index] <= 0) then
        A165_time_end(index)
    end
end

function A165_time_end(index)
    local unit = Tower_ALL[index]
    local timer = A165_Timers[index]
    UnitRemoveAbility( unit, GetId("T175"))
   -- DisplayTextToForce(GetPlayersAll(), "删除")
    DestroyTimer(timer)
    A165_Timers[index] = nil
    A165_TarNumber[index] = nil
end
