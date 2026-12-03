acHyhxVoApi={
	name="hyhx"
}

function acHyhxVoApi:getAcVo()
	return activityVoApi:getActivityVo("hyhx")
end

function acHyhxVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt-24*3600)
	end
	return str
end

function acHyhxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHyhxVoApi:isOver()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-24*3600 then
		return false
	end
	return true
end

function acHyhxVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHyhxVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHyhxVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHyhxVoApi:canReward()
	return false
end

function acHyhxVoApi:dispose()
end

