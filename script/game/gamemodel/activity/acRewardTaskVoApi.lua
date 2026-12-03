acRewardTaskVoApi={
}

function acRewardTaskVoApi:getAcVo()
	return activityVoApi:getActivityVo("xuanshangtask")
end

function acRewardTaskVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acRewardTaskVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRewardTaskVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRewardTaskVoApi:canReward()
	local acVo=self:getAcVo()
	--有完成的任务
	if acVo.taskTb then
		for k,v in pairs(acVo.taskTb) do
	        if v.s==2 then
	            return true
	        end
	    end
	end
    
    --有可兑换的奖励
    if acVo.shopData then
    	for k,v in pairs(acVo.shopData) do
	        if acVo.curSJ>v.price and v.n<v.limit then
	            return true
	        end
	    end
    end
    
	return false
end

function acRewardTaskVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

