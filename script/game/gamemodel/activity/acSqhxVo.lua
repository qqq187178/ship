acSqhxVo = activityVo:new()

function acSqhxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hxbuffCfg"
    require "luascript/script/config/gameconfig/sqhxCfg"
    self.last=0
    self.b=0
    self.i=0
    return nc
end

function acSqhxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = sqhxCfg["cfg"..data.cfg]
        end

        if data.b then
            self.b=data.b
        end

        if data.i then
            self.i=data.i
        end
        
        if data.last then
            self.last=data.last
        end
    end
end