
function N557_Damage(defUnit, realAtker)
    if(50 < GetRandomInt( 1, 100) and nil ~= realAtker) then
        IssueTargetOrder( defUnit, "banish", realAtker )
    else
        IssueTargetOrder( defUnit, "banish", defUnit )
    end
    --IssueTargetOrder( defUnit, "banish", defUnit )
    --DisplayTextToAll("虚无", 1)
end