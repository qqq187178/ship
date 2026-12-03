acYxzhqVo = activityVo:new()

function acYxzhqVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yxzhqCfg"
    return nc
end

function acYxzhqVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yxzhqCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.c then -- 当前累计的随机抽奖次数
            self.c = data.c
        end

        if data.zgFlag then -- 直购充值状态
            self.zgFlag = data.zgFlag
        end

        if data.v then -- 直购奖励领取状态
            self.v = data.v
        end
    end
end