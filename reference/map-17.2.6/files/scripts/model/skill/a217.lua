--无A杖巨浪
function A217_Action(unit,defUnit)
    local Lv = GetUnitAbilityLevel(unit, GetId('A217'))
    local tempname = "T276"
    if(GetUnitTypeId(unit) == GetId('G099')) then
        tempname = 'T471'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, tempname, Lv,1)
    IssueTargetOrder( temp, "acidbomb", defUnit )
    temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, 'T278', Lv,1)
    IssueTargetOrder( temp, "thunderbolt", defUnit )
end

--有A杖巨浪效果
function A217_A_Action(unit,skillTarLoc)
    local index = IsInTable(unit, Tower_ALL)
    --得到单位位置
    local point =  GetUnitLoc(unit)
    --等级
    local lv = GetUnitAbilityLevel(unit, GetId('A218'))
    local tempname = "T277"
    if(GetUnitTypeId(unit) == GetId('G099')) then
        tempname = 'T472'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), GetUnitLoc(unit), 0, tempname, GetUnitAbilityLevel(unit, GetId('A218')), 10,"q054")
    SetUnitUserData(temp, index)
    IssuePointOrderLoc( temp, "carrionswarm", skillTarLoc )
end

function A217_Damage(attacker, defUnit)
    local point = GetUnitLoc(defUnit)
    local index = GetUnitUserData(attacker)
    local lv = GetUnitAbilityLevel(attacker, GetId('A218'))
    local tempname = "T276"
    if(GetUnitTypeId(unit) == GetId('G099')) then
        tempname = 'T471'
    end
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, tempname, lv, 1 )
    SetUnitUserData(temp, index) 
    IssueTargetOrder( temp, "acidbomb", defUnit )
    temp = CreateTempAndSetAbilityLv(GetOwningPlayer(attacker), point, 0, 'T278', lv, 1 )
    SetUnitUserData(temp, index) 
    IssueTargetOrder( temp, "thunderbolt", defUnit )
 end
