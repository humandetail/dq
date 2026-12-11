A193_Unit = {}  

function Change_Skill_Lv(unit)
    local skillLvNew = GetUnitAbilityLevel(unit, GetId('A193'))
    local skillLvOld = GetUnitAbilityLevel(unit, GetId('T208'))
    if(0 >= skillLvNew) then
        return
    end
    if(IsYeMoNightBuff(unit)) then
        skillLvNew = skillLvNew + 6
    end
    --等级不匹配就更新
    if(skillLvOld ~= skillLvNew) then
        UnitAddAbility( unit, GetId('T208') )
        SetUnitAbilityLevel(unit, GetId('T208'), skillLvNew) 
        UnitMakeAbilityPermanent( unit, true, GetId('T208') )
        UnitAddAbility( unit, GetId('T209') )
        SetUnitAbilityLevel(unit, GetId('T209'), skillLvNew) 
        UnitMakeAbilityPermanent( unit, true, GetId('T209') )
    end
end

function A193_Action(unit)
    local index = GetUnitUserData(unit)
    A193_Unit[index] = unit
    Change_Skill_Lv(unit)
end
