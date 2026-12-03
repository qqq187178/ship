-- 军旅兑换 活动
acJldhVo = activityVo:new()

function acJldhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jldhCfg"
    return nc
end

function acJldhVo:updateSpecialData(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = jldhCfg["cfg"..data.cfg]
        self.appear = self.acCfg.version
    end

    if data.shop then
        self.shop = data.shop
    end

    -- 剩余兑换红色家具的次数
    if data.c then
        self.c = data.c
    end
end