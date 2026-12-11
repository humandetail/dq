local japi = require "jass.japi"
local function N525_Angle(angle)
    while(0 > angle) do
        angle = angle + 360
    end
    while(360 < angle) do
        angle = angle - 360
    end
    return angle
end

function N525_Action(  )
    local attacker = GetEventDamageSource()
    if(IsTemp(attacker)) then
        attacker = Tower_ALL[GetUnitUserData(attacker)]
    end
    if(nil == attacker) then
        return
    end
    local defUnit = GetTriggerUnit()
    local defFacing = GetUnitFacing(defUnit)
    defFacing = N525_Angle(defFacing)
    local x_a = GetUnitX(attacker)
    local x_b = GetUnitX(defUnit)
    local y_a = GetUnitY(attacker)
    local y_b = GetUnitY(defUnit)
    local x = x_a - x_b;
    local y = y_a - y_b;
    local z = math.sqrt(x * x + y * y);
    local angle = 180 / (math.pi / math.acos( x / z ));
    if (y < 0) then
		angle = -angle;
	elseif ((y == 0) and (x < 0)) then
		angle = 180;
    end
    angle = N525_Angle(angle)
    local angleCount = math.abs(angle - defFacing)
    --DisplayTextToForce(GetPlayersAll(), "攻击角度：" .. angle)
    --背后
    local subFlag = 0
    if(130 < angleCount and 230 > angleCount) then
        subFlag = 0.6
    --侧边
    elseif(60 < angleCount and 300 > angleCount) then
        subFlag = 0.3
    --前面
    else
        subFlag = 0.1
    end
    local damage = japi.GetEventDamage(0)
    japi.EXSetEventDamage(damage - damage * subFlag)
end