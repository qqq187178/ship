xxlMonsterVoApi={}

function xxlMonsterVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 获取受伤害值
function xxlMonsterVoApi:getBeAttNum(attVo, defVo)
	if attVo.isItem then
		return attVo.hitNum, nil,1.2
	else
		local attType
		if attVo.str=="monster" or attVo.str=="solider" then
			attType=attVo.colorType
		elseif attVo.str=="cell" then
			attType=attVo.lpType
		end

		local attNum=attVo.getLpAttNum and attVo:getLpAttNum() or attVo.attNum
		local defNum=defVo.defNum
		local kzState=self:getKzState(attType, defVo.colorType)
		local kzNum,scaleNum=self:getKzNum(kzState)

		local hitNum=math.max(sxrpgCfg.minDps, math.ceil((attNum-defNum)*kzNum))

		print("..........att1...........")
		print("defVo.str......",defVo.str)
		print("attType......",attType)
		print("defType......",defVo.colorType)
		print("attVo.attNum......",attVo.attNum)
		print("defVo.defNum......",defVo.defNum)
		print("scaleNum......",scaleNum)
		print("sxrpgCfg.minDps......",sxrpgCfg.minDps)
		print("hitNum......",hitNum)
		print("..........att2...........")
		return hitNum,kzState,scaleNum
	end
end

-- 克制加成
function xxlMonsterVoApi:getKzNum(kzState)
	local kz=1
	local scaleNum=1
	if kzState==XM_kzState_kz then
		kz=sxrpgCfg.restrain
		scaleNum=2
	elseif kzState==XM_kzState_beKz then
		kz=sxrpgCfg.beRestrain
		scaleNum=0.5
	end
	return kz,scaleNum
end

-- 克制状态 XM_state_kz_1
function xxlMonsterVoApi:getKzState(attType, defType)
	local kzState=XM_kzState_def
	local kz=XM_kzState_kz
	local beKz=XM_kzState_beKz

	if attType==XM_kzType1 then --1
		if defType==XM_kzType2 then --2
			kzState=kz
		elseif defType==XM_kzType4 then --4
			kzState=beKz
		end
	elseif attType==XM_kzType2 then --2
		if defType==XM_kzType3 then --3
			kzState=kz
		elseif defType==XM_kzType1 then--1
			kzState=beKz
		end
	elseif attType==XM_kzType3 then --3
		if defType==XM_kzType4 then --4
			kzState=kz
		elseif defType==XM_kzType2 then --2
			kzState=beKz
		end
	elseif attType==XM_kzType4 then --4
		if defType==XM_kzType5 or defType==XM_kzType1 then --5,1
			kzState=kz
		elseif defType==XM_kzType3 then --3
			kzState=beKz
		end
	elseif attType==XM_kzType5 then
		if defType==XM_kzType4 then
			kzState=kz
		end
	end
	return kzState
end