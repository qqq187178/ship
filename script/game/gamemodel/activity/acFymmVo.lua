acFymmVo = activityVo:new()

function acFymmVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/fymmCfg"
    return nc
end

function acFymmVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = fymmCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        -- 礼包可以购买的开始时间戳
        if data.ts then
            self.buySt = data.ts
        end

        if data.zglist then -- 礼包购买记录
            self.buyRecord = data.zglist
        end

        if data.gift then -- 礼包奖励领取记录
            self.rewardGotRecord = data.gift
        end

    end
end
