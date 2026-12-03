acZshpVoApi={
	
}
function acZshpVoApi:getAcVo()
	return activityVoApi:getActivityVo("zshp")
end

function acZshpVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZshpVoApi:canReward()
	local vo = self:getAcVo()
	if vo.status ~= 1 or vo.chargeGem > 0 then
		return true
	end
	return false
end

function acZshpVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end
