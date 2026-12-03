acJtczylVoApi={
	
}

function acJtczylVoApi:getAcVo()
	return activityVoApi:getActivityVo("jtczyl")
end

function acJtczylVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJtczylVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acJtczylVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJtczylVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJtczylVoApi:canReward()
	return false
end

function acJtczylVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


