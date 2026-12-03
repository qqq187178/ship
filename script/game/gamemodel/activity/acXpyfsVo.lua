acXpyfsVo = activityVo:new()

function acXpyfsVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xpyfsCfg"
    return nc
end

function acXpyfsVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = xpyfsCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.low==nil then
            self.low=0
        end

        if data.a1==nil then
            self.a1=0
        end

        if data.low then
            self.low = data.low -- 低级兑换次数
        end
        if data.shop then
            self.shop = data.shop -- 商店
        end
        if data.task then
            self.task = data.task -- 任务
        end
        if data.a1 then
            self.a1 = data.a1 -- 刷新券
        end
        if data.rk then
            self.rk = data.rk -- 进度奖励领取状态
        end
    end
end