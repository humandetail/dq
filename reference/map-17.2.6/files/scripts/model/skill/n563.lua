local N563_Eff = {}

function N563_Action(unit)
    local point = GetUnitLoc(unit)
    local eff = CreateEffAtLoc("eff_target.mdx", point, 5, 3.4)
    AddArrAny(N563_Eff, eff)
    RemoveLocation(point)
end

--被打断
function N563_Action_end(unit)
    for i,v in pairs(N563_Eff) do
        DestroyEffect(v)
    end
    N563_Eff = {}
end

--正常施法
function N563_Action_over(unit)
    if(0 == GetArrRealLen(N563_Eff)) then
        return
    end
    for i,v in pairs(N563_Eff) do
        DestroyEffect(v)
    end
    N563_Eff = {}
    local point = GetUnitLoc(unit)
    local temp = CreateTempAndSetAbilityLv(Player(11), point, 0, 'T112', 1, 1 )
    IssueImmediateOrder( temp, "stomp" )
    CreateEffAtLoc("ChaoXinXingCJB.MDX", point,1,1)
    RemoveLocation(point)
end