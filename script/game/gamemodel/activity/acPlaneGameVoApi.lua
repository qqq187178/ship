acPlaneGameVoApi={
	
}

function acPlaneGameVoApi:getAcVo()
	return activityVoApi:getActivityVo("planegame")
end

function acPlaneGameVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acPlaneGameVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acPlaneGameVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acPlaneGameVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acPlaneGameVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()

	return canReward
end

-- 活动时间的字符串
function acPlaneGameVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 获取某关的金币配置
function acPlaneGameVoApi:getGoldList(idx)
	return self:getAcVo().acCfg.goldLvList[idx]
end