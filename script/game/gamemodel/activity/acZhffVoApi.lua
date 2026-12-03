acZhffVoApi={

}

function acZhffVoApi:getAcVo()
	return activityVoApi:getActivityVo("recallpay")
end

function acZhffVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acZhffVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZhffVoApi:canReward()
	return false
end

function acZhffVoApi:isToday()
	return false
end

function acZhffVoApi:dispose()
end