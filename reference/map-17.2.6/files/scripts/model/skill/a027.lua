local japi = require "jass.japi"
function A027_Action(attacker)
    local defUnit = GetTriggerUnit()
    CreateTextTagByUnit("恩赐解脱", 0.03, defUnit)
    UnitKillUnit(attacker, defUnit)
    if(true == TxShow) then
        if(GetUnitTypeId(attacker) == GetId('G052')) then
            local defPos = GetUnitLoc(defUnit)
            local eff = CreateEffAtLoc("PhantomAssassin_C1.mdx", defPos, 4, 1.2)
            local angle = AngleBetweenPoints(GetUnitLoc(attacker), defPos)
            japi.EXEffectMatRotateZ( eff, angle)

            eff = CreateEffAtLoc("PhantomAssassin_C2.mdx", defPos, 4, 1.2)
            japi.EXEffectMatRotateZ( eff, angle)

            eff = CreateEffAtLoc("PhantomAssassin_C3A.mdx", defPos, 4, 1.2)
            japi.EXEffectMatRotateZ( eff, angle)
            CreateEffByUnit("AZ_PA_C.mdx", attacker, "weapon", 4, 0.7)
        else
            CreateEffByUnit("Abilities\\Spells\\NightElf\\Taunt\\TauntCaster.mdl", defUnit, "origin", 2, 1)
        end
    end
end

function A027_Get_probability( attacker )
    local num = 2
    if(1 == Game_Mode) then
        num = 4
    end
    --如果是镜像
    if(IsUnitIllusion(attacker)) then
        num = 1
    end
    return GetRandomInt(0, 1000) < num
end
