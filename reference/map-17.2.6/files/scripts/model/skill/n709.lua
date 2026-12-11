function N709_Action(defUnit)
    local lifePre = GetUnitLifePre(defUnit)
    local level = 1
    if(0.12 > lifePre) then
        level = 10
    elseif(0.21 > lifePre) then
        level = 9
    elseif(0.31 > lifePre) then
        level = 8
    elseif(0.41 > lifePre) then
        level = 7
    elseif(0.51 > lifePre) then
        level = 6
    elseif(0.61 > lifePre) then
        level = 5
    elseif(0.71 > lifePre) then
        level = 4
    elseif(0.81 > lifePre) then
        level = 3
    elseif(0.91 > lifePre) then
        level = 2
    end
    if(level == GetUnitAbilityLevel(defUnit, GetId('N709'))) then
        return
    end
    SetUnitAbilityLevel(defUnit, GetId('N709'), level)
end