function A058_Action(unit,defUnit)
    -- 在目标头上拉屎
    if(true == TxShow) then
        if(GetUnitTypeId(unit) == GetId('G096')) then
            CreateEffByUnit("Hero_OgreMagi_N2S_B_Target_Continue.mdx", defUnit, "head", 0.1,1)
            CreateEffByUnit("Hero_OgreMagi_N2S_D_Target.mdx", defUnit, "origin", 0.1,1)
            CreateEffByUnit("Hero_OgreMagi_N2S_F_Target.mdx", defUnit, "origin", 0.1,1)
        else
            CreateEffByUnit("Abilities\\Spells\\Other\\Incinerate\\FireLordDeathExplode.mdl", defUnit, "head", 1)
        end
    end
end