acRcxl1VoApi={
	
}

function acRcxl1VoApi:getAcVo()
	return activityVoApi:getActivityVo("rcxl1")
end

function acRcxl1VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRcxl1VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRcxl1VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acRcxl1VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRcxl1VoApi:canReward()
	return false
end

function acRcxl1VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


