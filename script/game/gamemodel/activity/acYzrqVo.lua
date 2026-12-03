acYzrqVo = activityVo:new()

function acYzrqVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yzrqCfg"
    return nc
end

function acYzrqVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yzrqCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        -- 活动道具
        if data.a1 then
            self.a1 = data.a1
        end

        -- 商品兑换数量
        if data.shop then
            self.shop = data.shop
        end

        -- 特权
        if data.vip then
            self.vip = data.vip -- {充值进度, 奖励领取flag}
        end
    end
end

function acYzrqVo:addItem(key, addValue)
    local curNum = self.a1 or 0
    self.a1 = curNum + addValue
end