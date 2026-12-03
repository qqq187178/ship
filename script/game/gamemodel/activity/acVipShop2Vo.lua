acVipShop2Vo = dailyActivityVo:new()
function acVipShop2Vo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/vipshopCfg"    
    return nc
end

function acVipShop2Vo:updateData(data)
    if data ~= nil then
        -- print_r(data, "acVipShop2Vo")
        
        --外观展示
        self.appear = 1

        if data.cfg then
            self.acCfg = G_clone(vipshopCfg["cfg"..data.cfg])
        end

        --------------------------------------
        -- 玩家已购次数集合
        if data.info then
            self.buyTb = data.info
        end
        --上次更新时间
        if data.reset then
            self.reset = data.reset
        end
    end
end
