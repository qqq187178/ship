acZglbVo = activityVo:new()

function acZglbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zglbCfg"
    require "luascript/script/config/gameconfig/zgmatchCfg"
    return nc
end

function acZglbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zglbCfg["cfg"..data.cfg]
        end

        if data.b then
            self.b=data.b
        end

        if data.g then
            self.g=data.g
        end

        if data.l then
            self.l =data.l
        end

    end
end