acPjyzVoApi={
	name="pjyz",
}

function acPjyzVoApi:getAcVo()
	return activityVoApi:getActivityVo("pjyz")
end

function acPjyzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acPjyzVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acPjyzVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acPjyzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acPjyzVoApi:canDrawTask()
	local tkCfg=self:getAcVo().tk
	if tkCfg then
		for k,v in pairs(tkCfg) do
			if v.r==1 then
				return true
			end
		end
	end
	return false
end

function acPjyzVoApi:canReward()
	if self:isToday()==false then
		return true
	end

	return self:canDrawTask()
end

function acPjyzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

