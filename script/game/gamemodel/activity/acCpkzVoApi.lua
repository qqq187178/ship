acCpkzVoApi={
}

function acCpkzVoApi:getAcVo()
	return activityVoApi:getActivityVo("cpkz")
end

function acCpkzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acCpkzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCpkzVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCpkzVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCpkzVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acCpkzVoApi:canReward()
	local acVo=self:getAcVo()
    

	return false
end

function acCpkzVoApi:dispose()
end

