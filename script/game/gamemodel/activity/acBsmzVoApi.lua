acBsmzVoApi={
	name="bsmz",
}

function acBsmzVoApi:getAcVo()
	return activityVoApi:getActivityVo("bsmz")
end

function acBsmzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBsmzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et-3600*24 then
		return false
	end
	return true
end

function acBsmzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBsmzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acBsmzVoApi:canReward()

	local isfree=true							--是否是第一次免费
	if self:isToday()==true or self:acIsStop()==true then
		isfree=false
	end
	return isfree
    
end
