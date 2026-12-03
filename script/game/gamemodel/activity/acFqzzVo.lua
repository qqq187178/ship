acFqzzVo = activityVo:new()

function acFqzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acFqzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            require "luascript/script/config/gameconfig/fqzzCfg"
            self.acCfg = fqzzCfg["cfg"..data.cfg]
        end
        self.buyTimes = {}
        self.upgraded = {}
        self.getRwTimes = {}
        if data.gift then
            for k,v in pairs(data.gift) do
                self.buyTimes[k] = v[1]
                self.upgraded[k] = v[2]
                self.getRwTimes[k] = v[3]
            end
        end
        if data.task then
            self.task = data.task
        end
        if data.item then
            self.tz = data.item
        end
    end
end