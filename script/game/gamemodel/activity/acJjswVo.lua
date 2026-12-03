acJjswVo = activityVo:new()

function acJjswVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/jjswCfg"
    return nc
end

function acJjswVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = jjswCfg["cfg"..data.cfg]
            end
        end

        if self.task==nil then
            self.task = {}
        end
        if data.task then
            self.task = data.task
        end
        if self.shop==nil then
            self.shop = {}
        end
        if data.shop then
            self.shop = data.shop
        end
        if self.a1==nil then
            self.a1 = 0
        end
        if data.a1 then
            self.a1 = data.a1
        end
        if self.pos==nil then
            self.pos = {}
        end
        if data.pos then
            self.pos = data.pos
        end
        if self.posStr==nil then
            self.posStr = {0,0,0}
        end
        if data.posStr then
            self.posStr = data.posStr
        end
    end
end


