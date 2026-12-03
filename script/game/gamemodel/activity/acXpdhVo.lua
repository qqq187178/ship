acXpdhVo = activityVo:new()

function acXpdhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acXpdhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/xpdhCfg"
            self.acCfg = xpdhCfg["cfg"..data.cfg]
            if self.acCfg and self.acCfg.version then
                self.version = self.acCfg.version
                self.cfgIdx = data.cfg
            end
        end
		if data.resolve then
			self.resolveTb =data.resolve--分解次数
		end
		if data.exchange then
			self.exchangeTb =data.exchange--兑换次数
		end

        if data.last then
            self.refreshTs = data.last
        end
    end
end
