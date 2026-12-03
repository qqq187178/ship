acHfdzVoApi={
}

function acHfdzVoApi:getAcVo()
	return activityVoApi:getActivityVo("hfdz")
end

function acHfdzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acHfdzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acHfdzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHfdzVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHfdzVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHfdzVoApi:canReward()
	return false
end

function acHfdzVoApi:dispose()
end

