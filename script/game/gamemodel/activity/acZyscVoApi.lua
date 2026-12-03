acZyscVoApi={
}

function acZyscVoApi:getAcVo()
	return activityVoApi:getActivityVo("zysc")
end

function acZyscVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acZyscVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZyscVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZyscVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZyscVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZyscVoApi:canReward()
	local isfree=true
	if self:isToday()==true then
		isfree=false
	end
	return isfree
end

function acZyscVoApi:dispose()
end

