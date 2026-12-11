function A127_Study(skillUnit)
    local index = IsInTable(skillUnit, Tower_ALL)
    local Level = GetUnitAbilityLevel(skillUnit, GetId("A127"))
    Little_Bear_Add(index,Level)
    A127_Add(skillUnit,Level)
end

function Little_Bear_Add(index,Level)
    if (nil ~= DeLuYi_XiongLingHuoBan[index])then
        local Little_Bear = DeLuYi_XiongLingHuoBan[index]
        A127_Add(Little_Bear,Level)
        --DisplayTextToForce(GetPlayersAll(), "小熊" .. Level)
    end
end

function A127_Add(unit,Level)
    UnitRemoveAbility( unit, GetId("T138"))
    UnitAddAbility(unit,GetId("T138"))
    UnitMakeAbilityPermanent( unit, true, GetId("T138") )
    SetUnitAbilityLevel(unit, GetId("T138"),Level)
   -- DisplayTextToForce(GetPlayersAll(), "学习技能" .. Level)
end