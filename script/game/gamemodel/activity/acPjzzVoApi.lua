acPjzzVoApi={
	
}

function acPjzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("pjzz")
end

function acPjzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acPjzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acPjzzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acPjzzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acPjzzVoApi:canReward()
	return false
end

function acPjzzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


