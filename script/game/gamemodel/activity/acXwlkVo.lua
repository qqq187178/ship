-- 活动 星外来客
acXwlkVo = activityVo:new()

function acXwlkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xwlkCfg"
    return nc
end

function acXwlkVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = xwlkCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.cfg = data.cfg
        end
        if data.p1 then -- 商店道具
            self.coinNum = data.p1 
        end
        if data.gems then -- 累充数量
            self.chargeNum = data.gems
        end
        if data.top then
            self.topUpList = data.top
        end
        if data.shop then
            self.shopList = data.shop
        end
        if data.task then
            self.taskList = data.task
        end
        if data.p then
            self.myRankScore = data.p
        end
    end
end
