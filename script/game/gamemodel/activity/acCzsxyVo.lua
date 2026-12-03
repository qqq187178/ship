acCzsxyVo = activityVo:new()

function acCzsxyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/czsxyCfg"
    return nc
end

function acCzsxyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = czsxyCfg["cfg"..data.cfg]
        end

        if data.zgFlag then
            self.zgFlag = data.zgFlag
        end

        if data.rFlag then
            self.rFlag = data.rFlag
        end

    end
end