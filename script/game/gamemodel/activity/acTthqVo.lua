acTthqVo = activityVo:new()

function acTthqVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/tthqCfg"
    return nc
end

function acTthqVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = tthqCfg["cfg"..data.cfg]
            self.appear = 1
            if self.acCfg.appear then
                self.appear = self.acCfg.appear
            end
        end
        if data.p then
            self.p = data.p
        end
        if data.last then
            self.last = data.last
        end

    end
end