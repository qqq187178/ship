acyurenjieVoApi={
}

function acyurenjieVoApi:getAcVo()
	return activityVoApi:getActivityVo("foolday2018")
end

function acyurenjieVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acyurenjieVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acyurenjieVoApi:acIsDrawTime()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acyurenjieVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acyurenjieVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acyurenjieVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acyurenjieVoApi:canReward()
	local acVo=self:getAcVo()
    

	return false
end

function acyurenjieVoApi:dispose()
end

