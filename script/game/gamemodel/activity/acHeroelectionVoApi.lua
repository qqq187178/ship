acHeroelectionVoApi={
	name="heroelection",
}

function acHeroelectionVoApi:getAcVo()
	return activityVoApi:getActivityVo("heroelection")
end

function acHeroelectionVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acHeroelectionVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHeroelectionVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHeroelectionVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHeroelectionVoApi:canReward()
	local acVo=self:getAcVo()
    
	return false
end

function acHeroelectionVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

