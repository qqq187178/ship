acBind_ContinueRechargeVoApi = {}

function acBind_ContinueRechargeVoApi:getAcVo()
	return activityVoApi:getActivityVo("bindcontinueRecharge")
end

-- 得到活动总天数
function acBind_ContinueRechargeVoApi:getTotalDays()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if base.bindActive == 1 and acVo.rewardTime == 1 then
			return math.floor((acVo.et - acVo.st)/86400)
		else
			return math.floor((acVo.et - acVo.st)/86400) + 1
		end
	end
	return 0
end

-- 获得第day天需要的充值数
function acBind_ContinueRechargeVoApi:getNeedMoneyByDay(dayIndex)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if type(acVo.dayCfg) == "table" then
			local maxNum = SizeOfTable(acVo.dayCfg)
			if dayIndex <= maxNum then
				return tonumber(acVo.dayCfg[dayIndex])
			else
				return tonumber(acVo.dayCfg[maxNum])
			end
		else
			return tonumber(acVo.dayCfg)
		end
	end
	return 999999
end

-- 获得领取最终大奖需要连续充值的天数
function acBind_ContinueRechargeVoApi:getContinueNeedDay()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		return acVo.continueDay
	end
	return 999999
end

-- 最终大奖
function acBind_ContinueRechargeVoApi:getBigReward()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.bigReward ~= nil then
		return acVo.bigReward
	end
	return nil
end

-- 得到第day天的已充值金额
function acBind_ContinueRechargeVoApi:getRechargeByDay(day)
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.v ~= nil and type(acVo.v) == "table" and day <= SizeOfTable(acVo.v) then
		if acVo.v[day] ~= nil and tonumber(acVo.v[day]) > 0 then
			return tonumber(acVo.v[day])
		else
			return 0
		end
	end
	
	return 0
end

--得到已经连续充值的天数
function acBind_ContinueRechargeVoApi:getContinueDay()
	local days = 0
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.v ~= nil and type(acVo.v) == "table" then
		local currentDay = self:getCurrentDay()
		local need
		local needContinue = self:getContinueNeedDay()
		for i=1,currentDay do
			need = self:getNeedMoneyByDay(i)--领奖需要的充值数量
			if acVo.v[i] and acVo.v[i] >= need then
				days = days + 1
			elseif i ~= currentDay and days < needContinue then
				days = 0
			end
		end
	end
	
	return days
end

-- 玩家在线充值后，后台将新的充值金额推给前台，前台要强制更新数据
function acBind_ContinueRechargeVoApi:updateAfterRecharge(money)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local day = self:getCurrentDay() -- 当前是活动的第几天
		local recharge = self:getRechargeByDay(day)
		if recharge > 0 then
			acVo.v[day] = acVo.v[day] + money
		else
			if type(acVo.v) ~= "table" then
				acVo.v = {}
				for i=1,day do
					acVo.v[i] = 0
				end
			end
			acVo.v[day] = money
		end
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end

-- 得到当前时间是第几天
function acBind_ContinueRechargeVoApi:getCurrentDay()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local day
		if base.bindActive == 1 and acVo.rewardTime == 1 then
			day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st))/86400)
		else
			day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(acVo.st))/86400) + 1 -- 当前是活动的第几天
		end
		return day
	end
	return 0
end
-- 是否已领取最终大奖
function acBind_ContinueRechargeVoApi:checkIfHadReward()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.c ~= nil and acVo.c == 1 then
		return true
	end
	return false
end

--是否可以领取大奖
function acBind_ContinueRechargeVoApi:checkIfCanReward()
	local need = self:getContinueNeedDay()
	local had = self:getContinueDay()
	if had >= need then
		return true
	end
	return false
end

function acBind_ContinueRechargeVoApi:canReward()
    if self:checkIfHadReward() == false and self:checkIfCanReward() == true then
    	return true
    else
    	local days = self:getTotalDays()
    	for dIndex=1,days do
    		local had = self:checkIfHadRewardByDay(dIndex)
    		if had == false then
    			local canR = self:checkIfCanRewardByDay(dIndex)
    			if canR == true then
    				return true
    			end
    		end
    	end

    end
    return false
end


-- 更新充值记录
function acBind_ContinueRechargeVoApi:updateState()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		activityVoApi:updateShowState(acVo)
	    acVo.stateChanged = true -- 强制更新数据
	end
end

function acBind_ContinueRechargeVoApi:afterGetReward(dayIndex)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if dayIndex ~= nil then
            acVo.dayReward[tostring(dayIndex)] = 1
		else
			acVo.c = 1
		end
	end
	activityVoApi:updateShowState(acVo)
end

-- 每日可领取大奖
function acBind_ContinueRechargeVoApi:getDayReward(dayIndex)
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.reward ~= nil then
		return acVo.reward[dayIndex]
	end
	return nil
end


function acBind_ContinueRechargeVoApi:checkIfCanRewardByDay(dayIndex)
	local need = self:getNeedMoneyByDay(dayIndex)--领奖需要的充值数量
	local had = self:getRechargeByDay(dayIndex)
	if had >= need then
		return true
	end
	return false
end

function acBind_ContinueRechargeVoApi:checkIfHadRewardByDay(dayIndex)
	local acVo = self:getAcVo()
	dayIndex = tostring(dayIndex)
	if acVo ~= nil and acVo.dayReward[dayIndex] and acVo.dayReward[dayIndex] == 1 then
		return true
	end
	return false
end


function acBind_ContinueRechargeVoApi:getAddFlickerPIDbyDay(dayIndex)
	local acVo = self:getAcVo()
	if dayIndex ~= nil then
		if acVo ~= nil and acVo.flick ~= nil then
			return acVo.flick[dayIndex]
		end
	end
	if acVo ~= nil and acVo.endflick ~= nil then
		return acVo.endflick
	end
	return nil
end
