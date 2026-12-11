A190_DefUnit = {}
function A190_Action(unit,defUnit)

    if IsBOX(defUnit) or IsWorker(defUnit) then
        return
    end
    
    local index = GetUnitUserData(unit)
    local point = GetUnitLoc(unit)
    A190_DefUnit[index] = defUnit
    local skillLv = GetUnitAbilityLevel(unit, GetId('A190'))
    local addMANA 
    if(skillLv == 6) then
        addMANA = 400
    elseif(skillLv == 5) then
        addMANA = 350
    elseif(skillLv == 4) then
        addMANA = 300
    elseif(skillLv == 3) then
        addMANA = 250
    elseif(skillLv == 2) then
        addMANA = 200
    else
        addMANA = 150
    end
    
    local skillTemp = "T206" 
    if(Has_A_Item(unit))then
        addMANA = addMANA + GetUnitState(defUnit, UNIT_STATE_MAX_MANA) * 0.13
        skillTemp = "T211" 
    end
    addMANA = GetUnitState(defUnit, UNIT_STATE_MANA) + addMANA
    if GetUnitState(defUnit, UNIT_STATE_MAX_MANA) < addMANA then
        addMANA = GetUnitState(defUnit, UNIT_STATE_MAX_MANA)
    end

    if(GetUnitTypeId(unit) == GetId('G116')) then
        CreateEffByUnit("Hero_KeeperOfTheLight_N1S_C_Target.mdx", defUnit, "origin", 1)
    else
        CreateEffByUnit("Abilities\\Spells\\Items\\AIim\\AIimTarget.mdl", defUnit, "origin", 1)
    end
    
    SetUnitState( defUnit, UNIT_STATE_MANA, addMANA)

    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(defUnit), point, 0,skillTemp, 1, 0.5 )
    SetUnitUserData(temp, index)
    IssueTargetOrder( temp, "bloodlust", defUnit )
end