acSyktVo = activityVo:new()
function acSyktVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/syktCfg"
    return nc
end

function acSyktVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.acCfg = syktCfg["cfg"..data.cfg]
        end
        if data.queue then
            self.queue = data.queue
        end
        if data.freeNum then
            self.ktTimes = data.freeNum
        end
    end
end