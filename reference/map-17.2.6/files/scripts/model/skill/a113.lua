local A113_Timers = {}
local A113_Loc = {}

--守卫降临主函数
function A113_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local timer = CreateTimer()
    local index = IsInTable(unit, Tower_ALL)
    --判断小精灵是否自己飞
    A113_Timers[index] = timer
    A113_Loc[index] = skillTarLoc
    -- DisplayTextToForce(GetPlayersAll(),index)
    TimerStart(timer, 0.1, false, A113_time_end)
end

function A113_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A113_Timers)
    local defUnit = A111_113_tar[index]
    local unit = Tower_ALL[index]
    -- DisplayTextToForce(GetPlayersAll(),111111)
    --判断小精灵是否自己飞
    local effBefore = ""
    local eff = ""
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G057')) then
            effBefore = "jieyi_tpG.mdx"
            eff = "jieyi_tp_doneG.mdx"
        elseif(GetUnitTypeId(unit) == GetId('G058')) then
            effBefore = "jieyi_tp.mdx"
            eff = "jieyi_tp_done.mdx"
        else
            eff = "Abilities\\Spells\\Other\\Charm\\CharmTarget.mdl"
        end
    end

    if("" ~= effBefore) then
        CreateEffAtLoc(effBefore, GetUnitLoc(unit), 1, 1)
    end
    if(nil ~= defUnit)then
        SetUnitPositionLoc(defUnit, A113_Loc[index])
        SetUnitPositionLoc(unit,GetTempUnitLoc(A113_Loc[index],400))
        -- DisplayTextToForce(GetPlayersAll(), GetHeroStr(defUnit,true))
--[[         if(true == eff) then
            CreateEffByUnit("Abilities\\Spells\\Other\\Charm\\CharmTarget.mdl", unit, "origin", 1.0)
        end ]]

        --春季本 带着友方英雄飞255次
        Mall_ActivityTask_Update(GetOwningPlayer(unit),3,1)
    else
        -- DisplayTextToForce(GetPlayersAll(),GetHeroStr(unit,true))
        SetUnitPositionLoc(unit, A113_Loc[index])
    end
    DestroyTimer(timer)
    A113_Timers[index] = nil
    A113_Loc[index] = nil
    if("" ~= eff) then
        CreateEffAtLoc(eff, GetUnitLoc(unit), 1, 2)
    end
end
