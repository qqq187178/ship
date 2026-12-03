acTjlbVo = activityVo:new()

function acTjlbVo:new(type)
    local nc = {}
    nc.type = type
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/tjlbCfg"
    return nc
end

function acTjlbVo:updateSpecialData(data)
    if data ~= nil then
        if data.version then
            self.version = data.version
            self.acCfg = tjlbCfg["cfg"..data.version]
        end

        if data.tjlb.info.record then
            self.record = data.tjlb.info.record
        end

        if data.gmGift then
            self.gmGift = data.gmGift
        end
        if data.allianceBoxLv then
            self.allianceBoxLv = data.allianceBoxLv
        end
    end
end

function acTjlbVo:canReward()
     return false
end