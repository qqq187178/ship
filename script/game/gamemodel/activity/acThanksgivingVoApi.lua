acThanksgivingVoApi={
}

function acThanksgivingVoApi:getAcVo()
	return activityVoApi:getActivityVo("thanksgiving")
end

function acThanksgivingVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acThanksgivingVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acThanksgivingVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acThanksgivingVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acThanksgivingVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acThanksgivingVoApi:canReward()
	local acVo=self:getAcVo()
    

	return false
end

function acThanksgivingVoApi:dispose()
end

