acSeadrillVoApi={
	name="Seadrill",
}

function acSeadrillVoApi:getAcVo()
	return activityVoApi:getActivityVo("seadrill")
end

function acSeadrillVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSeadrillVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSeadrillVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSeadrillVoApi:canReward()

	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end
