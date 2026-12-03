acQiXiVoApi = {}

function acQiXiVoApi:getAcVo()
	return activityVoApi:getActivityVo("qixi")
end

function acQiXiVoApi:getAcRewardCfg()
	-- return activityCfg["totalRecharge"]
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.reward
	end
	return nil
end

function acQiXiVoApi:getCostCfg()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.cost
	end
	return nil
end

function acQiXiVoApi:getCfgLen()
	local acCfg = self:getAcRewardCfg()
	if acCfg ~= nil then
		return SizeOfTable(acCfg)
	end
	return 0
end

-- 获取活动期间使用掉的钻石数量
function acQiXiVoApi:getTotalMoney()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return tonumber(acVo.v)
	end
	return 0
end

-- 玩家在线充值后，后台将新的充值金额推给前台，前台要强制更新数据
function acQiXiVoApi:addTotalMoney(money)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.v = acVo.v + money
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end


function acQiXiVoApi:canReward()
	local acCfg = self:getAcRewardCfg()
	if acCfg ~= nil then
		local rewardLen = SizeOfTable(acCfg)
		if rewardLen ~= nil and rewardLen > 0 then
			for i=1,rewardLen do
				if self:checkIfCanRewardById(i) == true and self:checkIfHadRewardById(i) == false then
					return true
				end
			end
		end
	end	
	return false
end

function acQiXiVoApi:getNeedMoneyById(id)
	local acCfg = self:getCostCfg()
	if acCfg ~= nil then
		return tonumber(acCfg[id])
	end
	return 0
end

function acQiXiVoApi:checkIfHadRewardById(id)
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.get ~= nil then
		for k,v in pairs(acVo.get) do
			if v == id then
				return true
			end
		end
	end
	return false
end

function acQiXiVoApi:checkIfCanRewardById(id)
	local needMoney = self:getNeedMoneyById(id)
	local money = self:getTotalMoney()
	if needMoney ~= nil and money >= needMoney then
		return true
	end
	return false
end

function acQiXiVoApi:getRewardById(id)
	local acCfg = self:getAcRewardCfg()
	if acCfg ~= nil then
		return acCfg[id]
	end
	return nil
end

function acQiXiVoApi:afterGetReward(id)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local had = false
		for k,v in pairs(acVo.get) do
			if v == id then
				had = true
			end
		end
		if had == false then
			table.insert(acVo.get,id)
		end
	end
	activityVoApi:updateShowState(acVo)
	acVo.stateChanged = true
end
