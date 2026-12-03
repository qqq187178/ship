acAliencampsiteVoApi={
}

function acAliencampsiteVoApi:getAcVo()
	return activityVoApi:getActivityVo("aliencampsite")
end

function acAliencampsiteVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acAliencampsiteVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAliencampsiteVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAliencampsiteVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAliencampsiteVoApi:canReward()
	local acVo=self:getAcVo()
    
    if isFree==true then
    	return true
    end

    local taskList=acVo:getTaskInfo()
    if taskList then
    	for k,v in pairs(taskList) do
	    	if v.state==1 then
	    		return true
	    	end
	    end
    end

	return false
end

function acAliencampsiteVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAliencampsiteVoApi:dispose()
end

