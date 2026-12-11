local japi = require "jass.japi"
function H043_Damage(realAtker,attacker, defUnit)

end

function H043_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --召狼
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A167')))
    then
        IssueImmediateOrder( attacker, "spiritwolf" )
        return
    end
    --变狼
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A169')))
    then
        IssueImmediateOrder( attacker, "metamorphosis" )
        return
    end
    --召狼皮肤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A308')))
    then
        IssueImmediateOrder( attacker, "spiritwolf" )
        return
    end
    --变狼皮肤
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A309')))
    then
        IssueImmediateOrder( attacker, "metamorphosis" )
        return
    end
end