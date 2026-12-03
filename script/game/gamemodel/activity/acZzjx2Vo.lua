acZzjx2Vo = activityVo:new()

function acZzjx2Vo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zzjx2Cfg"
    return nc
end

function acZzjx2Vo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zzjx2Cfg["cfg"..data.cfg]
        end

        if data.charge then
            self.charge = data.charge
        end

    end
end