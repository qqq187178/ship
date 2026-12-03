acCskfVo = activityVo:new()

function acCskfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/cskfCfg"
    return nc
end

function acCskfVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = cskfCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        -- 活动道具
        for i=1, 10, 1 do
            if data["a"..i] then
                self["a"..i] = data["a"..i]
            end
        end
        -- vip点数
        if data.vp then
            self.vp = data.vp
        end

        -- 最近一次钻石购买抽奖道具的时间戳
        if data.dts then
            self.dts = data.dts
        end

        -- 当日钻石购买抽奖道具次数
        if data.dnum then
            self.dnum = data.dnum
        end

        -- 商店购买记录
        if data.stb then
            self.shopList = data.stb
        end

        -- 自选生产程式生产记录
        if data.otb then
            self.otb = data.otb
        end
    end
end
