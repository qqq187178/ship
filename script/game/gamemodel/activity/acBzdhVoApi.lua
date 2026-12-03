acBzdhVoApi={
	name="bzdh",
}

function acBzdhVoApi:getAcVo()
	return activityVoApi:getActivityVo("bzdh")
end

function acBzdhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acBzdhVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBzdhVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBzdhVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acBzdhVoApi:canReward()
	local acVo=self:getAcVo()
    
	return false
end

function acBzdhVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

