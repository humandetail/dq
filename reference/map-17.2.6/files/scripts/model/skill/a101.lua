local japi = require 'jass.japi'
function A101_Action(unit,skillTarLoc)
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A101'))
    local damage = 200 + 400 * skillLv
    local eff = "Units\\NightElf\\Wisp\\WispExplode.mdl"
    local time = 0.8
    --判断是哪个皮肤
    if(GetUnitTypeId(unit) == GetId('G060')) then
        time = 0.2
        eff = "PsiWave.mdx"
    end
    SetMagicDamagePoint( unit,time,800,loc_x,loc_y,damage )
    -- DisplayTextToForce(GetPlayersAll(),350+150 * skillLv, false)
    if(true == TxShow) then
        CreateEffAtLoc(eff,skillTarLoc, 1,2.4)
        --PsiWave.mdx
    end

    RemoveLocation(skillTarLoc)
end
