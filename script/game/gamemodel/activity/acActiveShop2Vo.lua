acActiveShop2Vo = activityVo:new()

function acActiveShop2Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/activeShop2Cfg"
    return nc
end

function acActiveShop2Vo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = activeShop2Cfg["cfg"..data.cfg]
        end

        if data.s then --商店购买情况，两个页面
            self.s1 = data.s[1]
            self.s2 = data.s[2]
            self.s3 = data.s[3]
        end

    end
end