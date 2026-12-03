acWlzcmVoApi={
}

function acWlzcmVoApi:getAcVo()
	return activityVoApi:getActivityVo("wlzcm")
end

function acWlzcmVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWlzcmVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end


function acWlzcmVoApi:canReward()
	return false
end

function acWlzcmVoApi:dispose()
end

