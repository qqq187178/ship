acJzgfVo = activityVo:new()

function acJzgfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jzgfCfg"
    return nc
end

function acJzgfVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jzgfCfg["cfg"..data.cfg]
        end

        if data.shop then
            self.shop = data.shop
        end


        if data.tk then
            self.task = data.tk
        end

        if data.cnum then --合成次数
            self.cnum = data.cnum
        end
    end
end
