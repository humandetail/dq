local japi = require "jass.japi"
function H022_Damage(realAtker,attacker, defUnit)
    
end

function H022_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --精准光环
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A071')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A184')) or Unit_Ability_Has_Cool_Down(attacker, GetId('A211')))
    then
        IssueImmediateOrder( attacker, "berserk")
        return
    end
end