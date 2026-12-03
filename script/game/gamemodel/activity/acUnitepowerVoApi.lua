acUnitepowerVoApi={
}

function acUnitepowerVoApi:getAcVo()
	return activityVoApi:getActivityVo("unitepower")
end

function acUnitepowerVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acUnitepowerVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acUnitepowerVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acUnitepowerVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acUnitepowerVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acUnitepowerVoApi:canReward()
	local acVo=self:getAcVo()
	return false
end

function acUnitepowerVoApi:dispose()
end

