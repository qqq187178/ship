acZzjxVo = activityVo:new()

function acZzjxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zzjxCfg"
    return nc
end

function acZzjxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zzjxCfg["cfg"..data.cfg]
        end

        if data.charge then
            self.charge = data.charge
        end

        if data.allianceBoxLv then
            self.allianceBoxLv = data.allianceBoxLv--军团礼包等级
        end

    end
end