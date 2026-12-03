acJtzgVoApi={
}

function acJtzgVoApi:getAcVo()
	return activityVoApi:getActivityVo("jtzg")
end

function acJtzgVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJtzgVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJtzgVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-24*3600 then
		return false
	end
	return true
end

function acJtzgVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJtzgVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJtzgVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJtzgVoApi:canReward()
	local acVo=self:getAcVo()
	return false
end

function acJtzgVoApi:dispose()
end

