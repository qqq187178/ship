acVipkhVoApi={
}

function acVipkhVoApi:getAcVo()
	return activityVoApi:getActivityVo("vipkh")
end

function acVipkhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acVipkhVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acVipkhVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acVipkhVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acVipkhVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acVipkhVoApi:canReward()
	return false
end

function acVipkhVoApi:dispose()
end

