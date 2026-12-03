acAlientaskVoApi={
}

function acAlientaskVoApi:getAcVo()
	return activityVoApi:getActivityVo("alientask")
end

function acAlientaskVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acAlientaskVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAlientaskVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acAlientaskVoApi:isFree()
    if self:isToday()==true then
        return false
    else
        return true
    end
end

function acAlientaskVoApi:canReward()
	local acVo=self:getAcVo()
    
    if isFree==true then
    	return true
    end

    local acVo=self:getAcVo()
    local cfg=acVo.taskList
    if cfg then
    	for k,v in pairs(cfg) do
	    	if v.state==1 then
	    		return true
	    	end
	    end
    end

	return false
end

function acAlientaskVoApi:dispose()
	self.zhiYinV=true
	self.taVTb={true,false,false,false,false}
end

