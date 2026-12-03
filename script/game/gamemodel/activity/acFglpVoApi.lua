acFglpVoApi={
	
}

function acFglpVoApi:getAcVo()
	return activityVoApi:getActivityVo("fglp")
end

function acFglpVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFglpVoApi:canReward()
	local vo = self:getAcVo()
	if vo ~= nil and vo.acCfg ~= nil then
		for i = 1, #vo.acCfg.times do
			if vo.totalDraw ~= nil and vo.drawList~= nil and vo.totalDraw >= vo.acCfg.times[i] and vo.drawList[i] == 0 then
				return true
			end
		end

		for i = 1, #vo.acCfg.payList do
			if vo.totalGem ~= nil and vo.payList~= nil and vo.totalGem >= vo.acCfg.payList[i].gems and vo.payList[i] == 0 then
				return true
			end
		end
	end
	return false
end

function acFglpVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end
