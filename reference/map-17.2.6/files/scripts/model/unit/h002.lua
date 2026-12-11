
local japi = require "jass.japi"
function H002_Damage(realAtker,attacker, defUnit)
    --石化凝视  幻象不能触发
    if(GetUnitAbilityLevel(attacker, GetId('A007')) > 0 and false == IsUnitIllusion(attacker) and A007_Get_probability() > GetRandomInt(0, 100))
    then
        A007_Action1()
    end
end

function H002_Auto(attacker,unitG,tarGetUnit,defUnit,loc_x, loc_y, targetLoc)
    
end