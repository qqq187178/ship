acJewelfactoryVoApi={
	name="jewelfactory",
}

function acJewelfactoryVoApi:getAcVo()
	return activityVoApi:getActivityVo("jewelfactory")
end

function acJewelfactoryVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJewelfactoryVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acJewelfactoryVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJewelfactoryVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJewelfactoryVoApi:canReward()

	local isfree=true							--是否是第一次免费
	if self:isToday()==true or self:acIsStop()==true then
		isfree=false
	end
	return isfree
    
end
