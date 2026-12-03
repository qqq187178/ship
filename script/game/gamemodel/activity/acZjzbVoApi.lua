acZjzbVoApi={
	
}

function acZjzbVoApi:getAcVo()
	return activityVoApi:getActivityVo("zjzb")
end

function acZjzbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZjzbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZjzbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZjzbVoApi:canReward()
	return false
end

function acZjzbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


