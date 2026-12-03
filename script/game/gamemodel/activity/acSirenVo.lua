acSirenVo = activityVo:new()

function acSirenVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/sirenCfg"
    return nc
end

function acSirenVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = sirenCfg["cfg"..data.cfg]
        end

        if data.nb then
            self.isJY=data.nb==1
        end

        if data.npc then
            self.npc=data.npc
        end

        if data.t then
            self.lastNum=data.t
        end

        if data.b then
            self.buyNum=data.b
        end

        if data.p then
            self.curlevel=data.p
        end

        if data.hp then
            self.hp=data.hp
        end

        if data.last then
            self.last=data.last
        end

        if data.total then
            self.total=data.total
        end

    end
end