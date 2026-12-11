function A232_Action(unit)
    local index = GetUnitUserData(unit)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A232'))
    --UnitAddAbility(unit, GetId('T403'))
    -- DisplayTextToForce(GetPlayersAll(), "进来了")
    local unitG = CreateGroup()
    local point
    local temp
    GroupEnumUnitsInRange(unitG, 0, 0, 100000, null)
    for _ in _loop_() do
      defUnit = FirstOfGroup(unitG)
      if nil == defUnit then break end
        GroupRemoveUnit(unitG, defUnit)
        if (IsUnitOwnedByPlayer(defUnit, Player(11)) and GetUnitState(defUnit,UNIT_STATE_LIFE) > 0 and UnitIsHero(defUnit)) then
          point = GetUnitLoc(defUnit)
          temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T400',skillLv, 1)
          SetUnitUserData(temp, index)
          IssueTargetOrderById(temp, 852274, unit)
        end
    end
    if 1 == Game_Mode then
      point = GetUnitLoc(unit)
      temp = CreateTempAndSetAbilityLv(GetOwningPlayer(unit), point, 0, 'T400',skillLv, 1)
      SetUnitUserData(temp, index)
      IssueTargetOrderById(temp, 852274, unit)
      IssueTargetOrderById(temp, 852274, unit)
      IssueTargetOrderById(temp, 852274, unit)
    end
    GroupClear(unitG)
    DestroyGroup(unitG) 
end
--鬼影重重伤害处理
function A232_Damage_Change(unit,attacker,defUnit,damage)
  local ratio = 1
  if(IsUnitIllusion(attacker) and 0 == Game_Mode) then
      if(GetUnitTypeId(defUnit) == GetId('m999') or GetUnitTypeId(defUnit) == GetId('m998')) then
        if cur_monLv > 35 then
            ratio = 0.45
        else
            ratio = 0.4
        end
        --DisplayTextToForce(GetPlayersAll(), "金币增伤")
      else
        local Distance
        if damage > GetUnitState( defUnit, UNIT_STATE_LIFE) then
          --根据距离算出系数
          Distance = GetDistance(unit, defUnit )
          if (1200 > Distance) then 
              ratio = 1
              --DisplayTextToForce(GetPlayersAll(), "无效")
          else
            local unitGtemp = CreateGroup()
            local loc_x = GetUnitX(defUnit)
            local loc_y = GetUnitY(defUnit)
            GroupEnumUnitsInRange(unitGtemp, loc_x, loc_y, 1200, null)
            local temp
            for _ in _loop_() do
                temp = FirstOfGroup(unitGtemp)
                if (nil == temp) then break end
                GroupRemoveUnit(unitGtemp, temp)
                if(UnitIsPlayer(temp) and false == IsUnitOwnedByPlayer(temp, GetOwningPlayer(unit)) 
                    and 0 < GetUnitState(temp,UNIT_STATE_LIFE) and false == IsWorker(temp) and false == IsBOX(temp) and false == IsTemp(temp)) then
                      ratio = 0
                      --DisplayTextToForce(GetPlayersAll(), "减伤")
                    break
                end
            end
            GroupClear(unitGtemp)
            DestroyGroup(unitGtemp)
          end
        end
      end
  end
  return ratio
end
