acBind_DayRechargeVoApi = {}

function acBind_DayRechargeVoApi:getAcVo()
	return activityVoApi:getActivityVo("bindDayRecharge")
end

function acBind_DayRechargeVoApi:getAcCfg()
    local acVo = self:getAcVo()
	if acVo ~= nil then
		local regT=G_getWeeTs(playerVoApi:getRegdate())
		local curT=base.serverTime
		local dayNum = math.ceil((curT-regT)/86400)
		if acVo.rewardCfg and acVo.rewardCfg[dayNum] then
			return acVo.rewardCfg[dayNum]
		end
		return nil
	end
	return nil
end

function acBind_DayRechargeVoApi:getFlickCfg()
	local acCfg = self:getAcCfg()
	if acCfg ~= nil and acCfg.flick then
		return acCfg.flick
	end
end

function acBind_DayRechargeVoApi:getVersion( )
	local  acVo = self:getAcVo()
	if acVo then
		return acVo.version
	end
	return nil
end

function acBind_DayRechargeVoApi:getTodayMoney()
	local acVo = self:getAcVo()
	if acVo ~= nil and G_isToday(acVo.t) == true then
		return tonumber(acVo.v)
	end
	return 0
end

-- 玩家在线充值后，后台将新的充值金额推给前台，前台要强制更新数据
function acBind_DayRechargeVoApi:addTodayMoney(money)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if G_isToday(acVo.t) == true then
            acVo.v = acVo.v + money
        else
        	acVo.v = money
        	acVo.t = base.serverTime
        	acVo.rs=nil
			acVo.c = 0
			acVo.refreshTs = G_getWeeTs(base.serverTime) + 86400
		end
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end

function acBind_DayRechargeVoApi:getMaxNeedMoney()
	local acCfg = self:getAcCfg()
	local rewardLen = SizeOfTable(acCfg.cost)
	if rewardLen ~= nil and rewardLen > 0 then
		return self:getNeedMoneyById(rewardLen)
	end
end


function acBind_DayRechargeVoApi:canReward()
	local acCfg = self:getAcCfg()
	if acCfg ~= nil and acCfg.reward ~= nil then
		local rewardLen = SizeOfTable(acCfg.reward)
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

function acBind_DayRechargeVoApi:getNeedMoneyById(id)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil and acCfg.cost ~= nil then
		return tonumber(acCfg.cost[id])
	end
	return 0
end

function acBind_DayRechargeVoApi:checkIfHadRewardById(id)
	local acVo = self:getAcVo()
	id = tostring(id)
	if acVo ~= nil and acVo.rs ~= nil and acVo.rs[id]~=nil and acVo.rs[id]==1 then
		return true
	end
	return false
end

function acBind_DayRechargeVoApi:checkIfCanRewardById(id)
	local needMoney = self:getNeedMoneyById(id)
	local money = self:getTodayMoney()
	if needMoney ~= nil and money >= needMoney then
		return true
	end
	return false
end

-- 得到当前可以领取的奖励
function acBind_DayRechargeVoApi:getCurrentCanGetReward()
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		local rewardLen = SizeOfTable(acCfg.reward)
		if rewardLen ~= nil and rewardLen > 0 then
			for i=1,rewardLen do
				if self:checkIfCanRewardById(i) == true and self:checkIfHadRewardById(i) == false then
					return self:getRewardById(i), i
				end
			end
		end
	end	
	return nil
end

function acBind_DayRechargeVoApi:getRewardById(id)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil and acCfg.reward ~= nil then
		return acCfg.reward[id]
	end
	return nil
end

function acBind_DayRechargeVoApi:afterGetReward(data)
	local acVo = self:getAcVo()
	if acVo then
		acVo:updateSpecialData(data)
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true
	end
end

-- 从前一天过度到后一天时重新获取数据
function acBind_DayRechargeVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.t = G_getWeeTs(base.serverTime)
		acVo.c = 0
		acVo.v = 0
		acVo.rs=nil
		acVo.refreshTs = acVo.t + 86400
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true
	end
	
end