acQflx2018VoApi={
	name="qflx2018",
}

function acQflx2018VoApi:getAcVo()
	return activityVoApi:getActivityVo("qflx2018")
end

function acQflx2018VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQflx2018VoApi:getVersion()
    local vo=self:getAcVo()
    return vo.cfg
end

function acQflx2018VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acQflx2018VoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acQflx2018VoApi:getAllTankId()
	local vo=self:getAcVo()
	if vo and vo.unlock then
		return vo.unlock
	end
	return nil
end

function acQflx2018VoApi:lastNum()
	local vo=self:getAcVo()
	if vo and vo.ln then
		return vo.drawNum-vo.ln
	end
	return vo.drawNum
end

function acQflx2018VoApi:awardNum()
	local vo=self:getAcVo()
	if vo and vo.bn then
		return vo.bn
	end
	return vo.baseNum
end


function acQflx2018VoApi:getAwardHistory( ... )
	local vo=self:getAcVo()
	if vo and vo.rb then
		return vo.rb
	end
	return {}
end

function acQflx2018VoApi:canReward()

	local isfree=true							--是否是第一次免费
	if self:isToday()==true then
		isfree=false
	end
	return isfree
    
end
