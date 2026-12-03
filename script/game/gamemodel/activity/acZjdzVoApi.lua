acZjdzVoApi={
}

function acZjdzVoApi:getAcVo()
	return activityVoApi:getActivityVo("zjdz")
end

function acZjdzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acZjdzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-3600*24 then
		return false
	end
	return true
end

function acZjdzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZjdzVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZjdzVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZjdzVoApi:canReward()
	return false
end

function acZjdzVoApi:dispose()
end

