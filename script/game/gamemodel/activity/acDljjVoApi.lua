acDljjVoApi={

}

function acDljjVoApi:getAcVo()
	return acFFAcVoApi:getActivityVo("dljj")
end

function acDljjVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		vo:updateData(data)
		acFFAcVoApi:updateShowState(vo)
	end
end

function acDljjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDljjVoApi:canReward()
	local vo = self:getAcVo()
	if vo then
		return vo:canReward()
	end
	return false
end

function acDljjVoApi:allDone()
	local vo = self:getAcVo()
	if not vo then
		return true
	end
    require "luascript/script/config/gameconfig/dljjCfg"
	local cfg = dljjCfg
	for k,v in pairs(cfg.indexList) do
		if vo.gotTimes and vo.gotTimes[k] < v.dayMax then
			return false
		end
	end
	return true
end