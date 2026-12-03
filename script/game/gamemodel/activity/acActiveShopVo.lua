acActiveShopVo = activityVo:new()

function acActiveShopVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/activeShopCfg"
    return nc
end

function acActiveShopVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = activeShopCfg["cfg"..data.cfg]
            if not self.acCfg then
                self.acCfg = activeShopCfg["cfg1"]
            end
            self.appear = self.acCfg.appear
        end

        if data.s then --商店购买情况，两个页面
            self.s1 = data.s[1]
            self.s2 = data.s[2]
            self.s3 = data.s[3] or {}
        end

    end
end