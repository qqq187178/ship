acZzjx2VoApi={
	
}

function acZzjx2VoApi:getAcVo()
	return activityVoApi:getActivityVo("zzjx2")
end

function acZzjx2VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZzjx2VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZzjx2VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZzjx2VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZzjx2VoApi:canReward()
	local canReward = false
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		if vo and vo.acCfg then
			for k,v in pairs(vo.acCfg.chargeList) do
				if self:checkCanGetAward(k) == true then
					canReward = true
					break
				end
			end
		end
		if G_isGermony() and vo.charge == nil then --没数据说明免费的还没领
			canReward = true
		end	
	end
	return canReward
end

function acZzjx2VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZzjx2VoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

-- 价格的字符串
function acZzjx2VoApi:getBtnPrice(idx)
	local moneyNum=G_getMoney_ac(idx)
	if idx == 0 then
		moneyNum = "0"
	end
	local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    return mType.." "..moneyNum
end

-- 判断某个档位的是否有可领取的奖励
function acZzjx2VoApi:checkCanGetAward(index)
	local canGet = false
	local vo = self:getAcVo()
	if vo.charge and vo.charge[index] then
		for i = 1, #vo.charge[index] do
			local singleData = vo.charge[index][i]
			local singleCfg = vo.acCfg.chargeList[index][i]

			local curBuyNum = vo.charge[index][i][1] -- 已经购买的次数
			local curGetNum = vo.charge[index][i][2] -- 奖励已经领取的次数
			local buyLimit = singleCfg.limit-- 购买次数上限

			if curBuyNum > 0 and curGetNum < curBuyNum then
				canGet = true
			end
		end	
	end
	return canGet
end

-- 本地服模拟直购
function acZzjx2VoApi:zgTest(product_name, callBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zzjx2 then
			self:updateData(sData.data.zzjx2)
			if callBack then
				callBack(type, sData.data.zzjx2)
			end
		end
	end
	socketHelper:zzjx2_zgTest(product_name, requestCallBack)
end

-- 至臻精选主界面
function acZzjx2VoApi:showDialog(layerNum, refreshCallFunc, titleKey)
	local vo=self:getAcVo()
	local acTitle=titleKey or zdyhdzVoApi:getAcNameByKey("zzjx2")
	local openDialog=acZzjx2Dialog:new(refreshCallFunc)

	local vd
	if vo and (vo.version == 7 or vo.version == 8) then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	end
	sceneGame:addChild(vd,layerNum + 1)
end


