AttiredData = {
    atk = 0,                    --攻击
    atk_pro = 0,                --百分比攻击(%)
    atk_speed = 0,              --攻速(%)
    atk_crit = 0,               --普攻暴击率(%)
    atk_crit_dmg = 1,           --普攻暴击伤害(%)
    mag_crit = 0,               --法术暴击率
    mag_crit_dmg = 1,           --法术暴击伤害(%)
    attr = nil,                 --全属性[力量,敏捷,智力]
    attr_add = nil,             --全属性成长
    dmg_phy_pro = 0,            --物理伤害加成(%)
    dmg_mag_pro = 0,            --法术伤害加成(%)
    dmg_rea_pro = 0,            --神圣伤害加成(%)
    pene_phy = 0,               --物理穿透(%)
    pene_mag = 0,               --物理穿透(%)

    summoned = nil,             --召唤物

    dmg_pro_boss = 0,           --对boss增加百分比伤害(%)
    money_pro_moneyboss = 0,    --金币怪收益增加(%)
}

AttiredData.allAttiredData = {}

function AttiredData:Create(playerID)
    if AttiredData.allAttiredData[playerID] then
        return
    end
    print("Create Attired Data:" .. playerID)
    local newData = {}
    setmetatable(newData, AttiredData)
    AttiredData.__index = AttiredData
    AttiredData.allAttiredData[playerID] = newData

    newData.atk_crit = 0.05
    newData.atk_crit_dmg = 2
    newData.mag_crit_dmg = 2
    newData.attr = {0,0,0}
    newData.attr_add = {0,0,0}
    newData.summoned = {
        atk = 0,
        atk_pro = 0,
        atk_speed = 0,
        atk_crit = 0,
        atk_crit_dmg = 2,
        mag_crit = 0,
        mag_crit_dmg = 2,
        dmg_phy_pro = 0,
        dmg_mag_pro = 0,
        dmg_rea_pro = 0,
    }
end

function AttiredData.GetAttiredDataByID(playerID)
    local attiredData = AttiredData.allAttiredData[playerID]
    if not attiredData then
        AttiredData:Create(playerID)
    end
    return AttiredData.allAttiredData[playerID]
end