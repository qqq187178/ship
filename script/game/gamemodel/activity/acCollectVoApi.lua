acCollectVoApi={
}

function acCollectVoApi:getAcVo()
	return activityVoApi:getActivityVo("collect")
end

function acCollectVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acCollectVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCollectVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCollectVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCollectVoApi:canReward()
	local acVo=self:getAcVo()
    
	return false
end

function acCollectVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

