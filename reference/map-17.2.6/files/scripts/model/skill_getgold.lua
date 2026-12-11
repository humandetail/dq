--显示某些特殊技能所得金币  {playerId,skillName,heroName,goldNumber}  playerId 为 0 1 2 3 
Skill_GetGold_Arr = {

}

function ShowSkillGetGold()
	local player = GetTriggerPlayer()
	local playerId = GetPlayerId(player)
    --DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您通过|r|cFF66CD00吞噬|r额外所得的金币数为"..TunShi_GetGold_Arr[playerId].."|r")
    local arr = {}
    local flag = 0
    for i,v in pairs(Skill_GetGold_Arr) do
        arr = v
        if(playerId == arr[1]) then
            if(0 == flag) then
                flag = 1
                DisplayTextToPlayer(player, 0, 0, "|cFF66CD00您额外获得的金钱详情如下:|r")
            end
            DisplayTextToPlayer(player, 0, 0, "|cffffcc00"..arr[2].."|r["..arr[3].."]获得的金钱数为|r|cffffcc00"..arr[4].."|r。")
        end
    end
    if(0 == flag) then
        DisplayTextToPlayer(player, 0, 0, "|cffffcc00您额外获得的金钱数量为0。|r")
    end 
end

function UpDate_GetGold_Arr(playerId,skillName,heroName,addGoldNumber)
    local arr = {playerId,skillName,heroName,addGoldNumber}
    local index = -1
    for i,v in pairs(Skill_GetGold_Arr) do
        if(v[1] == arr[1] and v[2] == arr[2] and v[3] == arr[3]) then
            v[4] = v[4] + arr[4]
            index = i
            break
        end
    end
    if(-1 == index) then
        AddArrAny(Skill_GetGold_Arr, arr)
    end
end