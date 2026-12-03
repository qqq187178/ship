acBjwzVoApi={
	
}

function acBjwzVoApi:getAcVo()
	return activityVoApi:getActivityVo("bjwz")
end

function acBjwzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBjwzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBjwzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acBjwzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acBjwzVoApi:canReward()
	return false
end

function acBjwzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 玩家在线充值后，后台将新的充值金额推给前台，前台要强制更新数据
function acBjwzVoApi:addTodayMoney(money)
	local acVo = self:getAcVo()
	if acVo ~= nil then
        acVo.task[1] = acVo.task[1] + money
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end

function acBjwzVoApi:canReward()
	local vo = self:getAcVo()
	if vo ~= nil then
		local rechargeNum = vo.acCfg.recharge
		if vo.task and vo.task[1]~=nil and vo.task[2]~=nil then
			if math.floor((vo.task[1] - vo.task[2]*rechargeNum) / rechargeNum) > 0 then
				return true
			end
			return false
		end
	end
end


