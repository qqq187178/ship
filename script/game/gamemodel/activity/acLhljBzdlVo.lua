acLhljBzdlVo = activityVo:new()

function acLhljBzdlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/lhljBzdlCfg"
    return nc
end

function acLhljBzdlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = lhljBzdlCfg["cfg"..data.cfg]
        end

        if data.gemNum then
            self.gemNum = data.gemNum
        end

        if data.s then
            self.s = data.s
        end

        if data.day then
            if data.day > 3 then
                data.day = 3
            end
            self.day = data.day
        end

    end
end