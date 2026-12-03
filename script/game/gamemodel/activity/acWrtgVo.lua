acWrtgVo = activityVo:new()

function acWrtgVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/wrtgCfg"
    return nc
end

function acWrtgVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.acCfg = wrtgCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.cInfo then -- 跨服购买（每个商品的购买总次数）
            self.cinfo = data.cInfo
        end

        if data.r then -- 反钻领取数量 0未领取
            self.r = data.r
        end

        if data.shop then -- 商店购买（个人购买次数）
            self.shop = data.shop
        end

        if data.score then -- 积分奖励领取状态 0未领取 1已领取
            self.score = data.score
        end

        if data.tscore then -- 积分值（总计应该获得的）
            self.tscore = data.tscore
        end
    end
end