acJqqfVoApi={
	name="Jqqf"
}

function acJqqfVoApi:getAcVo()
	return activityVoApi:getActivityVo("jqqf")
end

function acJqqfVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acJqqfVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJqqfVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJqqfVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJqqfVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJqqfVoApi:canReward()
	return false
end

function acJqqfVoApi:dispose()
end

