function A319_Action(unit, skillID)
    local effurl
    if (skillID == GetId('A331')) then
        effurl = "Hero_OmniscientKnight_N4S_G_Target.mdx"
    else
        effurl = "Abilities\\Spells\\Human\\Resurrect\\ResurrectCaster.mdl"
    end
    CreateEffByUnit(effurl,unit, "overhead", 1, 1.0 )
end