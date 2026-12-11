function i246_Acition(unit)
    local RandomCount = GetRandomInt(1,6)
    local defUnit = GetTriggerUnit()
    if (1 == RandomCount) then
        local HeroState = GetRandomInt(5,30)
        local HeroStr = GetHeroStr(unit, false)
        SetHeroStr( unit, HeroStr + HeroState, true )
        CreateTextByUnit("力量增加 " .. HeroState, 0.025, defUnit, 1 , 255 , 0, 0)
    elseif (2 == RandomCount) then
        local HeroState = GetRandomInt(5,30)
        local HeroAgi = GetHeroAgi(unit, false)
        SetHeroAgi( unit, HeroAgi + HeroState, true )
        CreateTextByUnit("敏捷增加 " .. HeroState, 0.025, defUnit, 1, 0 , 255, 0)
    elseif (3 == RandomCount) then
        local HeroState = GetRandomInt(5,30)
        local HeroInt = GetHeroInt(unit, false)
        SetHeroInt( unit, HeroInt + HeroState, true )
        CreateTextByUnit("智力增加 " .. HeroState, 0.025, defUnit, 1, 0 , 0, 255)
    elseif (4 == RandomCount) then
        local HeroHP_MP = GetRandomInt(200,400)
        local HeroLife = GetUnitState(unit, UNIT_STATE_MAX_LIFE)
        SetUnitState( unit, UNIT_STATE_MAX_LIFE, HeroLife + HeroHP_MP)
        SetUnitState(unit,UNIT_STATE_LIFE , HeroLife + HeroHP_MP)
        CreateTextByUnit("血量增加 " .. HeroHP_MP, 0.025, defUnit, 1, 255 , 99, 71)
    elseif(5 == RandomCount) then
        local HeroHP_MP = GetRandomInt(200,400)
        local HeroMana = GetUnitState(unit, UNIT_STATE_MAX_MANA)
        SetUnitState( unit, UNIT_STATE_MAX_MANA, HeroMana + HeroHP_MP)
        SetUnitState(unit,UNIT_STATE_MANA , HeroMana + HeroHP_MP)
        CreateTextByUnit("法力值增加 " .. HeroHP_MP, 0.025, defUnit, 1, 255 , 0, 255)
    else
        --设置当前单位的攻击力
        local HeroAttack = GetRandomInt(30,60)
        SetUnitState(unit, ConvertUnitState(0x13), GetUnitState(unit, ConvertUnitState(0x13)) + HeroAttack)
        CreateTextByUnit("攻击力增加" .. HeroAttack, 0.025, defUnit, 1, 255 , 255, 0)
    end
    -- DisplayTextToForce(GetPlayersAll(), RandomCount)
    if(true == TxShow) then
        CreateEffAtLoc("Abilities\\Spells\\NightElf\\TargetArtLumber\\TargetArtLumber.mdl", GetUnitLoc(unit), 2.5, 1.5)
    end
end

function CreateTextByUnit(content, size, unit, time, t_red , t_green, t_blue)
    time = time or 1.0
    local text = CreateTextTag()
    SetTextTagPermanent( text, false )
    SetTextTagText(text, content, size)
    SetTextTagPosUnit(text, unit, 0)
    SetTextTagColor(text, PercentTo255(t_red), PercentTo255(t_green), PercentTo255(t_blue), PercentTo255(100))
    SetTextTagVelocity( text, 0.0001, 0.05 )
    SetTextTagLifespan( text, time )
    return
end