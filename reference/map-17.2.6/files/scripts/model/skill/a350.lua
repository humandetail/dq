

function A350_end(unit,skillTarLoc)
    if nil ~= unit and nil ~= skillTarLoc then
        SetUnitPositionLoc(unit, skillTarLoc)
        if(true == TxShow) then
            CreateEffByUnit("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", unit, "origin", 1.0)
        end
    end
end

function A350_Action(unit,skillTarLoc)
    delayTimeRunFunc(A350_end,0.1,{unit,skillTarLoc})
end
