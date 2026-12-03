acYhhzVoApi={
	
}

function acYhhzVoApi:getAcVo()
	return activityVoApi:getActivityVo("yhhz")
end

function acYhhzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYhhzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acYhhzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acYhhzVoApi:canReward()
	return false
end

function acYhhzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


