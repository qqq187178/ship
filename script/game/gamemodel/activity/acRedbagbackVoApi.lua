acRedbagbackVoApi={
}

function acRedbagbackVoApi:getAcVo()
	return activityVoApi:getActivityVo("redbagback")
end

function acRedbagbackVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acRedbagbackVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRedbagbackVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRedbagbackVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acRedbagbackVoApi:canReward()

	return false
end

function acRedbagbackVoApi:dispose()
end

