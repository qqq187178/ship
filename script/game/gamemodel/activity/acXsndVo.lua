acXsndVo = activityVo:new()

function acXsndVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xsndCfg"
    return nc
end

function acXsndVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xsndCfg["cfg"..data.cfg]
        end
    end
end