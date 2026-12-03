-- 活动 双12
acDouble12Vo = activityVo:new()

function acDouble12Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/double12Cfg"
    return nc
end

function acDouble12Vo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = double12Cfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.r then
            self.r = data.r --已领取
        end
        if data.giftBuy then
            self.giftBuy = data.giftBuy --已购买
        end
    end
end
