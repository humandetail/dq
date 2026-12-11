local A155_DefUnit = {}
local A155_Timers = {}
local A155_Rate = {}
function A155_Action(unit,defUnit)
    local index = IsInTable(defUnit, A155_DefUnit)
    local timer = A155_Timers[index]
    local limitRate = 5
    --普通最多叠加5次，神杖能够叠加10次。
    if(Has_A_Item(unit)) then
        limitRate = 10
    end
    --深渊boss和商店BOSS以及肉山极限是1层
    if(2 == Game_Mode or IsShopBoss(defUnit) or GetUnitTypeId(defUnit) == GetId('mBOS')) then
        limitRate = 1
    end

    if(timer ~= nil) then
        DestroyTimer(timer)
        A155_Rate[index] = A155_Rate[index] + 1
        if(A155_Rate[index] > limitRate) then
            A155_Rate[index] = limitRate
        end
    else
        A155_Rate[index] = 1
    end
    timer = CreateTimer()
    A155_Timers[index] = timer
    A155_DefUnit[index] = defUnit
    TimerStart(timer, 4, false, A155_time_end)
    --伤害逻辑 
    local damage = (GetUnitState(defUnit, UNIT_STATE_LIFE) * 0.03) * A155_Rate[index]  + 1000
    SetPhyDamage(unit, defUnit, damage)


    local eff = "darkmending.mdx"
    local timeEff = 2
    --判断是哪个皮肤
    if(GetUnitTypeId(unit) == GetId('G064')) then
        eff = "HAJT1.mdx"
        timeEff = 0.5
    end
    CreateEffByUnit(eff, defUnit, "overhead", timeEff)
    
end

function A155_time_end()
    local timer = GetExpiredTimer()
    local index = IsInTable(timer, A155_Timers)
    local defUnit = A155_DefUnit[index]
    DestroyTimer(timer)
    A155_Timers[index] = nil
    A155_DefUnit[index] = nil
    A155_Rate[index] = nil
end
