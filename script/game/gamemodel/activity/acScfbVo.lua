--首充翻倍

acScfbVo = activityVo:new()

function acScfbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/firstChargeDoubleCfg"
    return nc
end

function acScfbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = firstChargeDoubleCfg["cfg"..data.cfg]
        end

        if data.s then
            self.buytb = data.s
        end
    end
end