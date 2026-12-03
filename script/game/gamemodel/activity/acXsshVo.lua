acXsshVo = activityVo:new()

function acXsshVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xsndCfg"
    return nc
end

function acXsshVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            local xssh = G_requireLua("config/gameconfig/xssh")
            self.acCfg = xssh[self.version]
        end

        if data.dn then
            self.dInfo = data.dn
        end

        if data.score then
            self.score = data.score
        end
        
        if data.sreward then
            self.scoreR = data.sreward
        end
        
        if data.activebox then
            self.buy = data.activebox
        end

        if data.rw then
            self.rw = data.rw
        end
    end
end