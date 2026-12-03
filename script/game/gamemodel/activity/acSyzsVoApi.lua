acSyzsVoApi={
}

function acSyzsVoApi:getAcVo()
	return activityVoApi:getActivityVo("syzs")
end

function acSyzsVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acSyzsVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSyzsVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSyzsVoApi:getRetrunTb()
	local vo=self:getAcVo()
	local cfg=vo.acCfg
	if vo.p==0 then
		return cfg.firstPool
	elseif vo.p==1 then
		local info=cfg.pool1[vo.i]
		return {info.cost, info.get}
	elseif vo.p==2 then
		local info=cfg.pool2[vo.i]
		return {info.cost, info.get}
	end
	return {}
end

function acSyzsVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.canget and vo.canget>0 then
		return true
	end
	return false
end

