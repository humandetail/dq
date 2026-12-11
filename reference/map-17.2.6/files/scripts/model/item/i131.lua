local japi = require "jass.japi"

function i131_Action2(killUnit, deathUnit, item)
    local addCount = 1
    if(UnitIsHero(deathUnit)) then
        addCount = 5
    end
    local tarCount = GetItemCharges(item) + addCount
    if(1400 <= tarCount) then
        RemoveItem(item)
        UnitAddItem( killUnit, CreateItem(GetId('i132'), GetUnitX(killUnit), GetUnitY(killUnit)) )
        --刀圈春季本 妖刀炼魂
        Mall_ActivityTask_Update(GetOwningPlayer(killUnit),4,1)
        return
    end
    SetItemCharges(item, tarCount)
end