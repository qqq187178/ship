acYxrqVo = activityVo:new()

function acYxrqVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yxrqCfg"
    return nc
end

function acYxrqVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yxrqCfg["cfg"..data.cfg]
        end

        if data.task then
            self.task = data.task
        end

        -- if data.charge then
        --     self.charge = data.charge
        -- end
    end
end