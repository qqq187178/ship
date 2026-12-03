acJjzzVoApi={
}

function acJjzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("jjzz")
end

function acJjzzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acJjzzVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJjzzVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJjzzVoApi:getCost()
	local vo=self:getAcVo()
	local cfg=vo.acCfg.heroList[ vo.key[1] ][ vo.key[2] ]
	return cfg.cost1,cfg.cost2
end

function acJjzzVoApi:canReward()
	return false
end

