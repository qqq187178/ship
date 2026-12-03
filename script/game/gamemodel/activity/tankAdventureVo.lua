tankAdventureVo = activityVo:new()

function tankAdventureVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/gjwf"
    return nc
end

function tankAdventureVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg

            local acCfg = G_requireLua("config/gameconfig/gjwf")
            self.acCfg = acCfg
        end
    end
end
