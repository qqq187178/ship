acJjzbVo = activityVo:new()

function acJjzbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jjzbCfg"
    return nc
end

function acJjzbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jjzbCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

		if data.resolve then
			self.resolveTb =data.resolve--分解次数
		end
		if data.exchange then
			self.exchangeTb =data.exchange--兑换次数
		end

        if data.last then
            self.last=data.last

            if data.gift then
                self.gift = data.gift
            else
                self.gift = {}
            end

            if data.r then
                self.r = data.r
            else
                self.r = 0
            end
        end
    end
end
