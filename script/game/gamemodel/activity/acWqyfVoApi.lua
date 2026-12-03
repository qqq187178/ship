acWqyfVoApi = {
	name="wqyf",
}

function acWqyfVoApi:getAcVo()
	return activityVoApi:getActivityVo("wqyf")
end

function acWqyfVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acWqyfVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWqyfVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWqyfVoApi:canReward()
	local vo=self:getAcVo()

	return false
end

function acWqyfVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acWqyfVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWqyfVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end