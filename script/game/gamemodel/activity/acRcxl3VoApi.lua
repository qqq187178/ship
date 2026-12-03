acRcxl3VoApi={
	
}

function acRcxl3VoApi:getAcVo()
	return activityVoApi:getActivityVo("rcxl3")
end

function acRcxl3VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRcxl3VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRcxl3VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acRcxl3VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRcxl3VoApi:canReward()
	return false
end

function acRcxl3VoApi:getAndUpdateData()
	return false
end

function acRcxl3VoApi:getCfg()
	require "luascript/script/config/gameconfig/rcxl3Cfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	elseif rcxl3Cfg.cfg1 then
		return rcxl3Cfg.cfg1
	elseif rcxl3Cfg[1] then
		return rcxl3Cfg[1]
	end
end

function acRcxl3VoApi:showDialog()
	return false
end

function acRcxl3VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


