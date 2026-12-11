function H009_Damage(realAtker,attacker,defUnit)

end

function H009_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    --鱼人碎击
    if(Unit_Ability_Has_Cool_Down(attacker, GetId('A031')))
    then
        IssueImmediateOrder( attacker, "channel" )
        return
    end
end