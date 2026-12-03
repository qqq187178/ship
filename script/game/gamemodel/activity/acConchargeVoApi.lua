acConchargeVoApi = {
}

function acConchargeVoApi:getAcVo()
	return activityVoApi:getActivityVo("concharge")
end

-- 是否有可以领取的奖励
function acConchargeVoApi:canReward()
	return false
end

function acConchargeVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acConchargeVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end
