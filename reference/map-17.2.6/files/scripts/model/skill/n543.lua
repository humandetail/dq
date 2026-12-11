function N543_Action(defUnit )
    IssueImmediateOrder( defUnit, "charm" )
end

function N543_Skill(skillUnit)
    local loc = GetRectCenter(pos_arr_monster_path[GetRandomInt( 1, 24) - 1])
    --IssuePointOrderLoc( skillUnit, "blink", loc )
    SetUnitPositionLoc(skillUnit, loc)
    CreateEffAtLoc("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", loc, 2, 2)
    --CreateEffAtLoc("Abilities\\Spells\\Human\\MassTeleport\\MassTeleportCaster.mdl", GetUnitLoc(skillUnit), 2, 2)
end