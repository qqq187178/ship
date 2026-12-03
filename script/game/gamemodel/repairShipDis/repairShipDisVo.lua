repairShipDisVo=dailyActivityVo:new()
function repairShipDisVo:new(type)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.type=type
    return nc
end

function repairShipDisVo:canReward()
	if repairShipDisVoApi:checkNoticed() == true then
		return false
	end
	return true
end

function repairShipDisVo:updateData(data)
end

function repairShipDisVo:dispose()
	repairShipDisVoApi:clear()
end