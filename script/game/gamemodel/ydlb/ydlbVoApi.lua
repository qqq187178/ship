require "luascript/script/config/gameconfig/ydlbCfg"
ydlbVoApi=
{
	
}

function ydlbVoApi:setRewardState(param,endTime)
	self.haveRewardP = param
	if endTime then
		self.endTime = endTime
	end
end

function ydlbVoApi:isShowIcon()
	local version = 1
	if self.version then
		version = self.version
	end
	local lvLimit = ydlbCfg["cfg"..version].levelLimit
	if (G_checkSwitchOpen("ydlbSwitch") == true) and (self.haveRewardP and self.haveRewardP > 0 and (playerVoApi:getPlayerLevel() >= lvLimit or (self.charged and self.charged == 1))) and (self.endTime and self.endTime > base.serverTime) then
		return true
	end
	return false
end

function ydlbVoApi:getEndTime()
	if self.endTime then
		return self.endTime
	end
	return 0 
end

function ydlbVoApi:setVersion(param)
	self.version = param
end

function ydlbVoApi:getVersion()
	if self.version then
		return self.version
	else
		return 1
	end
end

function ydlbVoApi:setchargeFlag(param)
	if param then
		self.charged = param
	end
end