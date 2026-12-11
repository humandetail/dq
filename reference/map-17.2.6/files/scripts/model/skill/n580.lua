local N580_timer

local function N580_time_end()
    if(nil == N580_timer) then
        return
    end
    DestroyTimer(N580_timer)
    N580_timer = nil
end

function N580_Action(unit)
    if(nil ~= N580_timer) then
        return
    end
    N580_timer = CreateTimer()
    TimerStart(N580_timer, 0.1, false, N580_time_end)
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T108',1, 6.0 )
    CreateEffAtLoc("Objects\\Spawnmodels\\Other\\NeutralBuildingExplosion\\NeutralBuildingExplosion.mdl", point, 1, 1)
    IssueImmediateOrder( temp, "stomp")
end
