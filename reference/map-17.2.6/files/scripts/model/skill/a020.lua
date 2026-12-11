function A020_Action( defUnit )
    local skillUnit = GetTriggerUnit()
    local point = GetUnitLoc(skillUnit)
    --判断在数组中的位置 没得返回-1
    local index = IsInTable(skillUnit, Tower_ALL)
    local tempname = 'T056'
    local level = GetUnitAbilityLevel(skillUnit, GetId('A020'))
    if(GetUnitTypeId(skillUnit) == GetId('G101')) or (GetUnitTypeId(skillUnit) == GetId('G122')) then
        tempname = 'T469'
        level = GetUnitAbilityLevel(skillUnit, GetId('A279'))
    end
    -- 单位所有者 单位或者目标坐标 角度 哪个马甲 单位原技能等级 几秒消失
    local temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, tempname, level, 2,"q010" )
    -- 给一个标记  index值是技能施放者
    SetUnitUserData(temp, index)  
    -- 马甲对目标施法
    IssueTargetOrder( temp, "chainlightning", defUnit)


    if(Has_A_Item(skillUnit)) then
        local loc_x = GetUnitX(skillUnit)
        local loc_y = GetUnitY(skillUnit)
        local unitG = CreateGroup()
        GroupEnumUnitsInRange(unitG, loc_x, loc_y, 900, null)
        local tarGetUnit = hasMon(unitG)
        if (nil ~= tarGetUnit) then
            temp = CreateTempAndSetAbilityLv(GetOwningPlayer(skillUnit), point, 0, tempname, level, 2,"q010" )
            SetUnitUserData(temp, index)  
            IssueTargetOrder( temp, "chainlightning", tarGetUnit )
        end
        GroupClear(unitG)
        DestroyGroup(unitG)
    end

    RemoveLocation(point)
end

function A020_SkillDamage( skillUnit,defUnit,Damage)
    local loc_x = GetUnitX(defUnit)
    local loc_y = GetUnitY(defUnit)	
    --DisplayTextToForce(GetPlayersAll(), "进入了溢出"..Damage)	
    SetMagicDamagePoint( skillUnit,0,600,loc_x,loc_y,Damage )
    if(true == TxShow) then
        if(GetUnitTypeId(skillUnit) == GetId('G101')) then
            CreateEffAtLoc("Hero_Slayer_N6S_G_star.mdx", GetUnitLoc(defUnit), 0.1, 2.7) 
            CreateEffAtLoc("T1992.mdx", GetUnitLoc(defUnit), 1, 10) 
        elseif (GetUnitTypeId(skillUnit) == GetId('G122')) then
            CreateEffAtLoc("firenova_2.mdx", GetUnitLoc(defUnit), 0.1, 2.7) 
            CreateEffAtLoc("T1992.mdx", GetUnitLoc(defUnit), 1, 10) 
        else
            CreateEffAtLoc("firenova2.mdx", GetUnitLoc(defUnit), 0.5, 1)
        end
    end
end

