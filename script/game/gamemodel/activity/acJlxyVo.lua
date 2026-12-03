acJlxyVo = activityVo:new()

function acJlxyVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJlxyVo:updateSpecialData(data)
    if data.cfg then
        require "luascript/script/config/gameconfig/jlxyCfg"
        self.acCfg = jlxyCfg["cfg"..data.cfg]
    end
    if data.lotteryCount then
        self.progress = data.lotteryCount
    end
    if data.freeNum then
        self.free = data.freeNum
    end
    if data.boxNum then
        self.boxNum = data.boxNum
    end
    if data.shopExchangeTimes then
        self.buyTimes = data.shopExchangeTimes
    end
end