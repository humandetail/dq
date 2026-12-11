local japi = require "jass.japi"
function A132_Action(skillTarLoc)
    local unit = GetTriggerUnit()
    local loc_x = GetLocationX(skillTarLoc)
    local loc_y = GetLocationY(skillTarLoc)
    local skillLv = GetUnitAbilityLevel(unit, GetId('A132'))
    local unitG = CreateGroup()
    GroupEnumUnitsInRange(unitG, loc_x, loc_y, 500, null)
    local i = 0
    for _ in _loop_() do
        local mon = FirstOfGroup(unitG)
        if (nil == mon) then break end
        GroupRemoveUnit(unitG, mon)
        if(IsUnitOwnedByPlayer(mon, Player(11)) and 0 < GetUnitState(mon, UNIT_STATE_LIFE)) then 
            if(UnitIsHero(mon)) then
                i = i + 5
            else
                i = i + 1
            end
        end
    end
    GroupClear(unitG)
    DestroyGroup(unitG)
    --设置伤害
    local Damage =  i * skillLv * (GetUnitState(unit, ConvertUnitState(0x12)) + GetUnitState(unit, ConvertUnitState(0x13))) * 0.5
    SetPhyDamagePoint( unit,0,500,loc_x,loc_y,Damage )
    if(true == TxShow and GetUnitTypeId(unit) == GetId('G112')) then
        CreateEffAtLoc("T2120.mdx",skillTarLoc, 0.2,1)
    elseif(true == TxShow and (GetUnitTypeId(unit) == GetId('H037') or GetUnitTypeId(unit) == GetId('G062'))) then
        local eff = CreateEffAtLoc("overwhelmingodds.mdx",skillTarLoc, 0.2,1.5)
        japi.EXSetEffectSpeed(eff,4)
    end
    -- DisplayTextToForce(GetPlayersAll(), "压倒性优势伤害为 " .. Damage)
end

 