acSnowmanVoApi={
}

function acSnowmanVoApi:getAcVo()
	return activityVoApi:getActivityVo("snowman")
end

function acSnowmanVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acSnowmanVoApi:getVersion()
	local vo=self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acSnowmanVoApi:setTipFlag()
	self.tipFlag = true
end

function acSnowmanVoApi:getTipFlag()
	if self.tipFlag then
		return true
	end
	return false
end

function acSnowmanVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acSnowmanVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSnowmanVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSnowmanVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSnowmanVoApi:getMul()
    local vo=self:getAcVo()
	if vo and vo.mul then
		return vo.mul
	end
	return 5
end

function acSnowmanVoApi:canReward()
	return self:isFree()
end

function acSnowmanVoApi:dispose()
end

