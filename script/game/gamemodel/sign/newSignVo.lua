newSignVo = activityVo:new()

function newSignVo:new(type)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.type=type

    return nc
end

function newSignVo:updateSpecialData(data)

end

function newSignVo:canReward()
	return (signTotalVoApi:isTodaySign() == false or signTotalVoApi:isCanBigReward() == true)
end