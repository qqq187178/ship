acArmorCollectVoApi = {
}

function acArmorCollectVoApi:getAcVo()
	return activityVoApi:getActivityVo("armorCollect")
end

function acArmorCollectVoApi:getAcCfg()
	local acVo=self:getAcVo()
	if acVo and acVo.reward then
		return acVo.reward
	end
	return {}
end

function acArmorCollectVoApi:getCfgByIndex(index)
	local cfg = self:getAcCfg()
	if cfg ~= nil and index <= SizeOfTable(cfg) then
		return cfg[index]
	end
end

--返回采集数量+领奖状态(0不可领奖 1 可领奖 2 已经领奖)
function acArmorCollectVoApi:getCollectData(index)
	local acVo = self:getAcVo()
	if acVo and acVo.rewardData and index <= SizeOfTable(acVo.rewardData) then
		local rw = acVo.rewardData[index]
		if rw and SizeOfTable(rw) == 2 then
			return tonumber(rw[1]),tonumber(rw[2])
		end
	end
	return 0,0
end

-- 是否有可以领取的奖励
function acArmorCollectVoApi:canReward()
	local cfg = self:getAcCfg()
	if cfg ~= nil then
		local collectNum,hadReward,taskCfg
		for k,v in pairs(cfg) do
			collectNum,hadReward = self:getCollectData(k)
			taskCfg = v.t
			if taskCfg and taskCfg.n and collectNum >= taskCfg.n and hadReward ~= 2 then
				return true
			end
		end
	end
	return false
end

function acArmorCollectVoApi:checkIfCanRewardByIndex(index)
	local cfg = self:getCfgByIndex(index)
	if cfg ~= nil and cfg.t then
		local collectNum,hadReward=self:getCollectData(index)
		if collectNum >= cfg.t.n and hadReward ~= 2 then
			return true
		end
	end
	return false
end

function acArmorCollectVoApi:afterGetReward(index)
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.rewardData ~= nil and index <= SizeOfTable(acVo.rewardData) then
		if acVo.rewardData[index] and SizeOfTable(acVo.rewardData[index]) == 2 then
			acVo.rewardData[index][2] = 2
			activityVoApi:updateShowState(acVo)
			acVo.stateChanged = true -- 强制更新数据
		end
	end
end



