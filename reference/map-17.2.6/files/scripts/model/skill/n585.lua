local N585_Path = {4, 6, 23, 21}


function N585_end(unit,skillTarLoc)
    if nil ~= unit and nil ~= skillTarLoc then
        SetUnitPositionLoc(unit, skillTarLoc)
        if(true == TxShow) then
            CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", unit, "origin", 1.0)
        end
    end
end

function N585_Action(unit)
    local index = GetRandomInt(1, 4)
    local skillTarLoc = GetRectCenter(pos_arr_monster_path[N585_Path[index]])
    delayTimeRunFunc(N585_end,0.1,{unit, skillTarLoc})
end