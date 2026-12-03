acTechPlanVoApi={

}

function acTechPlanVoApi:getAcVo()
	return acFFAcVoApi:getActivityVo("techPlan")
end

function acTechPlanVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		vo:updateData(data)
		acFFAcVoApi:updateShowState(vo)
	end
end

function acTechPlanVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acTechPlanVoApi:canReward()
	local vo = self:getAcVo()
	if vo then
		return vo:canReward()
	end
	return false
end

function acTechPlanVoApi:getTotalLv(idx)
	local shipTypeTb = {1,2,4,8}
	local techIdTb = alienTechCfg.tree[ shipTypeTb[idx] ].tech
	local totalLv = 0
	for k,v in pairs(techIdTb) do
		totalLv = totalLv + alienTechVoApi:getTechLevel(v)
	end
	return totalLv
end