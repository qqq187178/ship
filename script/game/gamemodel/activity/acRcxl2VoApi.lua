acRcxl2VoApi={
	
}

function acRcxl2VoApi:getAcVo()
	return activityVoApi:getActivityVo("rcxl2")
end

function acRcxl2VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRcxl2VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRcxl2VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acRcxl2VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRcxl2VoApi:canReward()
	return false
end

function acRcxl2VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


