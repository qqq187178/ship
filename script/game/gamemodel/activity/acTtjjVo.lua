acTtjjVo = dailyActivityVo:new()

function acTtjjVo:new(type)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.type=type

	require "luascript/script/config/gameconfig/ttjjCfg"
	nc.collectSpeed=ttjjCfg.collectSpeed
	nc.collectNeed=ttjjCfg.collectNeed
	nc.goldDayLimit=ttjjCfg.goldDayLimit
	nc.goldAllLimit=ttjjCfg.goldAllLimit
    return nc
end

function acTtjjVo:updateData(data)
    if data ~= nil then
        if data.log then
			self.log=data.log
		end
    end
end

function acTtjjVo:dispose()
	
end


function acTtjjVo:canReward()
	local costNum=acTtjjVoApi:getTodayFund()
    local lastNum=self.goldDayLimit-costNum
    if lastNum>0 then
    	return true
    else
    	return false
    end
end