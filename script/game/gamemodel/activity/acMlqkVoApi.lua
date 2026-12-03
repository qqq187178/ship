acMlqkVoApi={
}

function acMlqkVoApi:getAcVo()
	return activityVoApi:getActivityVo("mlqk")
end

function acMlqkVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acMlqkVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acMlqkVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acMlqkVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acMlqkVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acMlqkVoApi:canReward()
	local vo=self:getAcVo()
	return false
end

function acMlqkVoApi:dispose()
end

