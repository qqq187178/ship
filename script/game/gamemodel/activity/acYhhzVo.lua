acYhhzVo = activityVo:new()

function acYhhzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yhhzCfg"
    return nc
end

function acYhhzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yhhzCfg["cfg"..data.cfg]
        end
		if data.buy then
            self.buy=data.buy
        end

    end
end