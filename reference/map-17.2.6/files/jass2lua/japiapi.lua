local japi = require 'jass.japi'
--globals from JapiConstantLib:
LIBRARY_JapiConstantLib = true
i_1 = _array_(0)
i_2 = _array_(0)
i_3 = _array_(0)
i_4 = _array_(0)
i_5 = _array_(0)
i_6 = _array_(0)
i_7 = _array_(0)
i_8 = _array_(0)
i_9 = _array_(0)
i_10 = _array_(0)
i_11 = _array_(0)
i_12 = _array_(0)
i_13 = _array_(0)
i_14 = _array_(0)
i_15 = _array_(0)
i_16 = _array_(0)
i_17 = _array_(0)
i_18 = _array_(0)
i_19 = _array_(0)
i_20 = _array_(0)
i_21 = _array_(0)
i_22 = _array_(0)
i_23 = _array_(0)
i_24 = _array_(0)
i_25 = _array_(0)
i_26 = _array_(0)
i_27 = _array_(0)
i_28 = _array_(0)
i_29 = _array_(0)
i_30 = _array_(0)
i_31 = _array_(0)
i_32 = _array_(0)

--endglobals from JapiConstantLib
--globals from japi:
LIBRARY_japi = true
japi_ht = InitHashtable()
japi___key = StringHash("jass")
--endglobals from japi
--globals from LocalActionLib:
LIBRARY_LocalActionLib = true
LocalActionLib___ht = japi_ht
LocalActionLib___key = StringHash("jass")
--endglobals from LocalActionLib
--globals from d3d:
LIBRARY_d3d = true
d3d___ht = japi_ht
d3d___key = StringHash("jass")
--endglobals from d3d
-- User-defined
udg_unit = nil
udg_item = nil
udg_destructable = nil
-- Generated
gg_trg_japi_________u = nil
gg_trg____japi___u = nil
gg_trg____d3d___u = nil
gg_trg_______japi___u = nil
gg_unit_Hamg_0025 = nil
gg_unit_Hblm_0002 = nil


--JASSHelper struct globals:
si__LOGFONT = 1
si__LOGFONT_F = 0
si__LOGFONT_I = 0
si__LOGFONT_V = _array_(0)
s__LOGFONT_font = _array_(0)
st__LOGFONT_onDestroy = nil
f__arg_this = nil


--Generated method caller for LOGFONT.onDestroy
function sc__LOGFONT_onDestroy(this)
	f__arg_this = this
	TriggerEvaluate(st__LOGFONT_onDestroy)
end

--Generated allocator of LOGFONT
function s__LOGFONT__allocate()
	local this = si__LOGFONT_F
	if this ~= 0 then
		si__LOGFONT_F = si__LOGFONT_V[this]
	else
		si__LOGFONT_I = si__LOGFONT_I + 1
		this = si__LOGFONT_I
	end
	if this > 8190 then
		DisplayTimedTextToPlayer(GetLocalPlayer(), 0, 0, 1000.0, "Unable to allocate id for an object of type: LOGFONT")
		return 0
	end

	si__LOGFONT_V[this] = -1
	return this
end

--Generated destructor of LOGFONT
function sc__LOGFONT_deallocate(this)
	if this == nil then
		DisplayTimedTextToPlayer(GetLocalPlayer(), 0, 0, 1000.0, "Attempt to destroy a null struct of type: LOGFONT")
		return
	elseif si__LOGFONT_V[this] ~= -1 then
		DisplayTimedTextToPlayer(GetLocalPlayer(), 0, 0, 1000.0, "Double free of type: LOGFONT")
		return
	end
	f__arg_this = this
	TriggerEvaluate(st__LOGFONT_onDestroy)
	si__LOGFONT_V[this] = si__LOGFONT_F
	si__LOGFONT_F = this
end

--library JapiConstantLib:
function JapiConstantLib_init_memory()
	i_1[8191] = 0
	i_2[8191] = 0
	i_3[8191] = 0
	i_4[8191] = 0
	i_5[8191] = 0
	i_6[8191] = 0
	i_7[8191] = 0
	i_8[8191] = 0
	i_9[8191] = 0
	i_10[8191] = 0
	i_11[8191] = 0
	i_12[8191] = 0
	i_13[8191] = 0
	i_14[8191] = 0
	i_15[8191] = 0
	i_16[8191] = 0
	i_17[8191] = 0
	i_18[8191] = 0
	i_19[8191] = 0
	i_20[8191] = 0
	i_21[8191] = 0
	i_22[8191] = 0
	i_23[8191] = 0
	i_24[8191] = 0
	i_25[8191] = 0
	i_26[8191] = 0
	i_27[8191] = 0
	i_28[8191] = 0
	i_29[8191] = 0
	i_30[8191] = 0
	i_31[8191] = 0
	i_32[8191] = 0

end
function JapiConstantLib_init()
	ExecuteFunc("JapiConstantLib_init_memory")
	return 1
end

--library JapiConstantLib ends
--library japi:





function Call(str)
	UnitId(str)
end
--获取鼠标在地图中的x轴
function GetMouseX()
	SaveStr(japi_ht, japi___key, 0, "()R")
	Call("GetMouseX")
	return LoadReal(japi_ht, japi___key, 0)
end
--获取鼠标在地图中的y轴
function GetMouseY()
	SaveStr(japi_ht, japi___key, 0, "()R")
	Call("GetMouseY")
	return LoadReal(japi_ht, japi___key, 0)
end




--==========================================================================
function EXGetUnitAbility(u, abilityId)
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(u))
	SaveInteger(japi_ht, japi___key, 2, abilityId)
	SaveStr(japi_ht, japi___key, 0, "(II)I")
	Call("EXGetUnitAbility")
	return LoadInteger(japi_ht, japi___key, 0)
end

-- yd japi ==================================================================
-- 技能----------------------------------------------------

--/<summary>技能属性 [JAPI]</summary>
function YDWEGetUnitAbilityState(u, abilcode, data_type)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, data_type)
	SaveStr(japi_ht, japi___key, 0, "(II)R")
	Call("EXGetAbilityState")
	return LoadReal(japi_ht, japi___key, 0)
end
--/<summary>技能数据 (整数) [JAPI]</summary>
function YDWEGetUnitAbilityDataInteger(u, abilcode, level, data_type)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, level)
	SaveInteger(japi_ht, japi___key, 3, data_type)
	SaveStr(japi_ht, japi___key, 0, "(III)I")
	Call("EXGetAbilityDataInteger")
	return LoadInteger(japi_ht, japi___key, 0)
end
--/<summary>技能数据 (实数) [JAPI]</summary>
function YDWEGetUnitAbilityDataReal(u, abilcode, level, data_type)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, level)
	SaveInteger(japi_ht, japi___key, 3, data_type)
	SaveStr(japi_ht, japi___key, 0, "(III)R")
	Call("EXGetAbilityDataReal")
	return LoadReal(japi_ht, japi___key, 0)
end
--/<summary>技能数据 (字符串) [JAPI]</summary>
function YDWEGetUnitAbilityDataString(u, abilcode, level, data_type)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, level)
	SaveInteger(japi_ht, japi___key, 3, data_type)
	SaveStr(japi_ht, japi___key, 0, "(III)S")
	Call("EXGetAbilityDataString")
	return LoadStr(japi_ht, japi___key, 0)
end
--/<summary>设置技能属性 [JAPI]</summary>
function YDWESetUnitAbilityState(u, abilcode, data_type, value)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, data_type)
	SaveReal(japi_ht, japi___key, 3, value)
	SaveStr(japi_ht, japi___key, 0, "(IIR)V")
	Call("EXSetAbilityState")
end
--/<summary>设置技能数据 (整数) [JAPI]</summary>
function YDWESetUnitAbilityDataInteger(u, abilcode, level, data_type, value)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, level)
	SaveInteger(japi_ht, japi___key, 3, data_type)
	SaveInteger(japi_ht, japi___key, 4, value)
	SaveStr(japi_ht, japi___key, 0, "(IIII)V")
	Call("EXSetAbilityDataInteger")
end
--/<summary>设置技能数据 (实数) [JAPI]</summary>
function YDWESetUnitAbilityDataReal(u, abilcode, level, data_type, value)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, level)
	SaveInteger(japi_ht, japi___key, 3, data_type)
	SaveReal(japi_ht, japi___key, 4, value)
	SaveStr(japi_ht, japi___key, 0, "(IIIR)V")
	Call("EXSetAbilityDataReal")
end
--/<summary>设置技能数据 (字符串) [JAPI]</summary>
function YDWESetUnitAbilityDataString(u, abilcode, level, data_type, value)
	SaveInteger(japi_ht, japi___key, 1, EXGetUnitAbility(u, abilcode))
	SaveInteger(japi_ht, japi___key, 2, level)
	SaveInteger(japi_ht, japi___key, 3, data_type)
	SaveStr(japi_ht, japi___key, 4, value)
	SaveStr(japi_ht, japi___key, 0, "(IIIS)V")
	Call("EXSetAbilityDataString")
end


--设置技能变身数据A
function EXSetAbilityAEmeDataA(ability_handle, value)
	SaveInteger(japi_ht, japi___key, 1, ability_handle)
	SaveInteger(japi_ht, japi___key, 2, value)
	SaveStr(japi_ht, japi___key, 0, "(II)B")
	Call("EXSetAbilityAEmeDataA")
	return LoadBoolean(japi_ht, japi___key, 0)
end

--单位变身
function YDWEUnitTransform(u, abilcode, targetid)
	UnitAddAbility(u, abilcode)
	YDWESetUnitAbilityDataInteger(u, abilcode, 1, 117, GetUnitTypeId(u))
	EXSetAbilityAEmeDataA(EXGetUnitAbility(u, abilcode), GetUnitTypeId(u))
	UnitRemoveAbility(u, abilcode)
	UnitAddAbility(u, abilcode)
	EXSetAbilityAEmeDataA(EXGetUnitAbility(u, abilcode), targetid)
	UnitRemoveAbility(u, abilcode)
end

-- 单位-------------------------------------------------------

--暂停单位
function EXPauseUnit(unit_handle, flag)
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(unit_handle))
	SaveBoolean(japi_ht, japi___key, 2, flag)
	SaveStr(japi_ht, japi___key, 0, "(IB)V")
	Call("EXPauseUnit")
end

--获取单位字符串
function EXGetUnitString(unitcode, Type)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveStr(japi_ht, japi___key, 0, "(II)S")
	Call("EXGetUnitString")
	return LoadStr(japi_ht, japi___key, 0)
end

--设置单位字符串
function EXSetUnitString(unitcode, Type, value)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveStr(japi_ht, japi___key, 3, value)
	SaveStr(japi_ht, japi___key, 0, "(IIS)B")
	Call("EXSetUnitString")
	return LoadBoolean(japi_ht, japi___key, 0)
end

--获取单位实数
function EXGetUnitReal(unitcode, Type)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveStr(japi_ht, japi___key, 0, "(II)R")
	Call("EXGetUnitReal")
	return LoadReal(japi_ht, japi___key, 0)
end

--设置单位实数
function EXSetUnitReal(unitcode, Type, value)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveReal(japi_ht, japi___key, 3, value)
	SaveStr(japi_ht, japi___key, 0, "(IIR)B")
	Call("EXSetUnitReal")
	return LoadBoolean(japi_ht, japi___key, 0)
end


--获取单位整数
function EXGetUnitInteger(unitcode, Type)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveStr(japi_ht, japi___key, 0, "(II)I")
	Call("EXGetUnitInteger")
	return LoadInteger(japi_ht, japi___key, 0)
end

--设置单位整数
function EXSetUnitInteger(unitcode, Type, value)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveInteger(japi_ht, japi___key, 3, value)
	SaveStr(japi_ht, japi___key, 0, "(III)B")
	Call("EXSetUnitInteger")
	return LoadBoolean(japi_ht, japi___key, 0)
end

--获取单位数组字符串
function EXGetUnitArrayString(unitcode, Type, index)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveInteger(japi_ht, japi___key, 3, index)
	SaveStr(japi_ht, japi___key, 0, "(III)S")
	Call("EXGetUnitArrayString")
	return LoadStr(japi_ht, japi___key, 0)
end

--设置单位数组字符串
function EXSetUnitArrayString(unitcode, Type, index, value)
	SaveInteger(japi_ht, japi___key, 1, unitcode)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveInteger(japi_ht, japi___key, 3, index)
	SaveStr(japi_ht, japi___key, 4, value)
	SaveStr(japi_ht, japi___key, 0, "(IIIS)B")
	Call("EXSetUnitArrayString")
	return LoadBoolean(japi_ht, japi___key, 0)
end
--设置单位面向角度(立即转向)
function EXSetUnitFacing(unit_handle, angle)
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(unit_handle))
	SaveReal(japi_ht, japi___key, 2, angle)
	SaveStr(japi_ht, japi___key, 0, "(IR)V")
	Call("EXSetUnitFacing")
end

--设置单位碰撞类型
function EXSetUnitCollisionType(enable, unit_handle, Type)
	SaveBoolean(japi_ht, japi___key, 1, enable)
	SaveInteger(japi_ht, japi___key, 2, GetHandleId(unit_handle))
	SaveInteger(japi_ht, japi___key, 3, Type)
	SaveStr(japi_ht, japi___key, 0, "(BII)V")
	Call("EXSetUnitCollisionType")
end

--设置单位移动类型
function EXSetUnitMoveType(unit_handle, Type)
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(unit_handle))
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveStr(japi_ht, japi___key, 0, "(II)V")
	Call("EXSetUnitMoveType")
end

--单位添加眩晕
function YDWEUnitAddStun(u)
	EXPauseUnit(u, true)
end

--单位删除眩晕
function YDWEUnitRemoveStun(u)
	EXPauseUnit(u, false)
end

--获取伤害数据
function EXGetEventDamageData(Type)
	--call SaveInteger(ht,key,1,Type)
	--call SaveStr(ht,key,0,"(I)I")
	--call Call("EXGetEventDamageData")
	--return LoadInteger(ht,key,0)
	return GetUnitGoldCost(Type)
end

--设置伤害
function EXSetEventDamage(Damage)
	--call SaveReal(ht,key,1,Damage)
	--call SaveStr(ht,key,0,"(R)B")
	--call Call("EXSetEventDamage")
	--return LoadBoolean(ht,key,0)
	japi.TeleportCaptain(Damage, 0.0)
	return true
end

--判断是否是物理伤害
function YDWEIsEventPhysicalDamage()
	return 0 ~= EXGetEventDamageData(1)
end
--判断是否是攻击伤害
function YDWEIsEventAttackDamage()
	return 0 ~= EXGetEventDamageData(2)
end

--判断是否是范围伤害
function YDWEIsEventRangedDamage()
	return 0 ~= EXGetEventDamageData(3)
end

--判断伤害类型
function YDWEIsEventDamageType(damageType)
	return damageType == ConvertDamageType(EXGetEventDamageData(4))
end

--判断武器类型
function YDWEIsEventWeaponType(weaponType)
	return weaponType == ConvertWeaponType(EXGetEventDamageData(5))
end

--判断攻击类型
function YDWEIsEventAttackType(attackType)
	return attackType == ConvertAttackType(EXGetEventDamageData(6))
end
--设置伤害
function YDWESetEventDamage(amount)
	return EXSetEventDamage(amount)
end

-- 物品----------------------------------------------------

--/<summary>设置物品数据 (字符串) [JAPI]</summary>
function YDWESetItemDataString(ItemTypeId, Type, Value)
	SaveStr(japi_ht, japi___key, 0, "(IIS)V")
	SaveInteger(japi_ht, japi___key, 1, ItemTypeId)
	SaveInteger(japi_ht, japi___key, 2, Type)
	SaveStr(japi_ht, japi___key, 3, Value)
	Call("EXSetItemDataString")
end
--/<summary>获取物品数据 (字符串) [JAPI]</summary>
function YDWEGetItemDataString(ItemTypeId, Type)
	SaveStr(japi_ht, japi___key, 0, "(II)S")
	SaveInteger(japi_ht, japi___key, 1, ItemTypeId)
	SaveInteger(japi_ht, japi___key, 2, Type)
	Call("EXGetItemDataString")
	return LoadStr(japi_ht, japi___key, 0)
end

--特效--------------------------------------------------------

--/<summary>设置特效坐标 [JAPI]</summary>
function EXSetEffectXY(Handle, x, y)
	SaveStr(japi_ht, japi___key, 0, "(IRR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, x)
	SaveReal(japi_ht, japi___key, 3, y)
	Call("EXSetEffectXY")
end

--/<summary>设置特效Z轴 [JAPI]</summary>
function EXSetEffectZ(Handle, z)
	SaveStr(japi_ht, japi___key, 0, "(IRR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, z)
	Call("EXSetEffectZ")
end

--/<summary>获取特效X轴 [JAPI]</summary>
function EXGetEffectX(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)R")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXGetEffectX")
	return LoadReal(japi_ht, japi___key, 0)
end

--/<summary>获取特效Y轴 [JAPI]</summary>
function EXGetEffectY(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)R")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXGetEffectY")
	return LoadReal(japi_ht, japi___key, 0)
end

--/<summary>获取特效Z轴 [JAPI]</summary>
function EXGetEffectZ(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)R")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXGetEffectZ")
	return LoadReal(japi_ht, japi___key, 0)
end

--/<summary>设置特效尺寸 [JAPI]</summary>
function EXSetEffectSize(Handle, size)
	SaveStr(japi_ht, japi___key, 0, "(IR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, size)
	Call("EXSetEffectSize")
end

--/<summary>获取特效尺寸 [JAPI]</summary>
function EXGetEffectSize(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)R")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXGetEffectSize")
	return LoadReal(japi_ht, japi___key, 0)
end

--/<summary>设置特效X旋转轴 [JAPI]</summary>
function EXEffectMatRotateX(Handle, x)
	SaveStr(japi_ht, japi___key, 0, "(IR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, x)
	Call("EXEffectMatRotateX")
end

--/<summary>设置特效Y旋转轴 [JAPI]</summary>
function EXEffectMatRotateY(Handle, y)
	SaveStr(japi_ht, japi___key, 0, "(IR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, y)
	Call("EXEffectMatRotateY")
end

--/<summary>设置特效Z旋转轴 [JAPI]</summary>
function EXEffectMatRotateZ(Handle, z)
	SaveStr(japi_ht, japi___key, 0, "(IR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, z)
	Call("EXEffectMatRotateZ")
end

--/<summary>设置特效比例 [JAPI]</summary>
function EXEffectMatScale(Handle, x, y, z)
	SaveStr(japi_ht, japi___key, 0, "(IRRR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, x)
	SaveReal(japi_ht, japi___key, 3, y)
	SaveReal(japi_ht, japi___key, 4, z)
	Call("EXEffectMatScale")
end

--/<summary>设置特效重置 [JAPI]</summary>
function EXEffectMatReset(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXEffectMatReset")
end

--/<summary>设置特效速率 [JAPI]</summary>
function EXSetEffectSpeed(Handle, speed)
	SaveStr(japi_ht, japi___key, 0, "(IR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, speed)
	Call("EXSetEffectSpeed")
end

--/<summary>设置可追踪物坐标 [JAPI]</summary>
function EXSetTrackableXY(Handle, x, y)
	SaveStr(japi_ht, japi___key, 0, "(IRR)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	SaveReal(japi_ht, japi___key, 2, x)
	SaveReal(japi_ht, japi___key, 3, y)
	Call("EXSetEffectXY")
end


--/<summary>获取可追踪物X轴 [JAPI]</summary>
function EXGetTrackableX(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)R")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXGetEffectX")
	return LoadReal(japi_ht, japi___key, 0)
end

--/<summary>获取可追踪物Y轴 [JAPI]</summary>
function EXGetTrackableY(Handle)
	SaveStr(japi_ht, japi___key, 0, "(I)R")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(Handle))
	Call("EXGetEffectY")
	return LoadReal(japi_ht, japi___key, 0)
end



function EXExecuteScript(str)
	SaveStr(japi_ht, japi___key, 0, "(S)S")
	SaveStr(japi_ht, japi___key, 1, str)
	Call("EXExecuteScript")
	return LoadStr(japi_ht, japi___key, 0)
end
-------------------模拟聊天----------------------------
function EXDisplayChat(p, chat_recipient, message)
	SaveStr(japi_ht, japi___key, 0, "(IIS)V")
	SaveInteger(japi_ht, japi___key, 1, GetHandleId(p))
	SaveInteger(japi_ht, japi___key, 2, chat_recipient)
	SaveStr(japi_ht, japi___key, 3, message)
	Call("EXDisplayChat")
end
function YDWEDisplayChat(p, chat_recipient, message)
	EXDisplayChat(p, chat_recipient, message)
end

-------------版本描述-------------------------------------

--获取地图名字
function GetMapName()
	SaveStr(japi_ht, japi___key, 0, "()S")
	Call("GetMapName")
	return LoadStr(japi_ht, japi___key, 0)
end

--获取魔兽版本
function GetGameVersion()
	SaveStr(japi_ht, japi___key, 0, "()I")
	Call("GetGameVersion")
	return LoadInteger(japi_ht, japi___key, 0)
end

--获取插件版本
function GetPluginVersion()
	SaveStr(japi_ht, japi___key, 0, "()S")
	Call("GetPluginVersion")
	return LoadStr(japi_ht, japi___key, 0)
end

function GetFuncAddr(f)
	SetHeroLevels(f)
	return LoadInteger(japi_ht, japi___key, 0)
end
function japiDoNothing()

end

function func_bind_trigger_name(functions, name)
	SaveStr(japi_ht, japi___key, 0, "(IS)V")
	SaveInteger(japi_ht, japi___key, 1, GetFuncAddr(functions))
	SaveStr(japi_ht, japi___key, 2, name)
	Call("func_bind_trigger_name")
end

function open_code_run_logs(open)
	local l = ""
	l = (l or "") .. "(function () "
	l = (l or "") .. "lfunc={}  lfunc_name={}"
	l = (l or "") .. "save_lfunc_info=function (func,name,index)index=1<<index lfunc[func]=index lfunc_name[index]=name end "
	l = (l or "") .. "save_lfunc_info('GetLocalPlayer','[本地玩家]',0)"
	l = (l or "") .. "save_lfunc_info('GetFps','[获取帧数]',1)"
	l = (l or "") .. "save_lfunc_info('GetChatState','[聊天状态]',2)"
	l = (l or "") .. "save_lfunc_info('GetCameraTargetPositionLoc','[当前镜头目标点]',3)"
	l = (l or "") .. "save_lfunc_info('GetCameraTargetPositionX','[当前镜头目标X坐标]',4)"
	l = (l or "") .. "save_lfunc_info('GetCameraTargetPositionY','[当前镜头目标Y坐标]',5)"
	l = (l or "") .. "save_lfunc_info('GetCameraTargetPositionZ','[当前镜头目标Z坐标]',6)"

	l = (l or "") .. "save_lfunc_info('GetCameraEyePositionLoc','[当前镜头源位置]',7)"
	l = (l or "") .. "save_lfunc_info('GetCameraEyePositionX','[当前镜头源X坐标]',8)"
	l = (l or "") .. "save_lfunc_info('GetCameraEyePositionY','[当前镜头源Y坐标]',9)"
	l = (l or "") .. "save_lfunc_info('GetCameraEyePositionZ','[当前镜头源Z坐标]',10)"

	l = (l or "") .. "save_lfunc_info('GetMouseX','[获取鼠标X轴]',11)"
	l = (l or "") .. "save_lfunc_info('GetMouseY','[获取鼠标Y轴]',12)"
	l = (l or "") .. "save_lfunc_info('GetMouseVectorX','[获取鼠标屏幕X轴]',13)"
	l = (l or "") .. "save_lfunc_info('GetMouseVectorY','[获取鼠标屏幕Y轴]',14)"

	l = (l or "") .. "end)() or '' "
	EXExecuteScript(l)

	l = ""

	l = (l or "") .. "(function () "

	l = (l or "") .. "get_jass_func_info=function (func_name) "
	l = (l or "") .. " return lfunc[func_name] or 0 "
	l = (l or "") .. "end "

	l = (l or "") .. "get_jass_func_msg=function (func_name_index)"
	l = (l or "") .. " return lfunc_name[func_name_index] or '' "
	l = (l or "") .. "end "

	l = (l or "") .. "local storm=require 'jass.storm' "
	l = (l or "") .. "local ss=storm.load('war3map.j') "
	l = (l or "") .. "ss:gsub('function%s+([%w_]+)%s+takes(.-)endfunction',function (name,code)\n"
	l = (l or "") .. "code=code:gsub('function%s+','function_'):gsub('//[^\\n]-\\n','')\n"
	l = (l or "") .. "code:gsub('([%w_]+)',function (str) "
	l = (l or "") .. "if lfunc[str]~=nil then "
	l = (l or "") .. "local flag=lfunc[name] or 0 "
	l = (l or "") .. "lfunc[name]=flag | lfunc[str] "
	l = (l or "") .. "end "
	l = (l or "") .. "end) "
	l = (l or "") .. "end) "
	l = (l or "") .. "ss=nil  return '' "
	l = (l or "") .. "end)() or '' "
	EXExecuteScript(l)
	SaveStr(japi_ht, japi___key, 0, "(B)V")
	SaveBoolean(japi_ht, japi___key, 1, open)
	Call("open_code_run_logs")
end



function initializePlugin()
	ExecuteFunc("japiDoNothing")
	StartCampaignAI(Player(PLAYER_NEUTRAL_AGGRESSIVE), "callback")
	Call(I2S(GetHandleId(japi_ht)))
	SaveStr(japi_ht, japi___key, 0, "(I)V")
	--SaveInteger(japi_ht, japi___key, 1, GetFuncAddr(japiDoNothing))
	Call("SaveFunc")
	ExecuteFunc("japiDoNothing")
	return 0
end
