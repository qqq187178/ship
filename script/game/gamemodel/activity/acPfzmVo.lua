acPfzmVo = activityVo:new()

function acPfzmVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/pfzmCfg"
    return nc
end

function acPfzmVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = pfzmCfg["cfg"..data.cfg]
            self.appear=self.acCfg.appear
        end
		if data.exc then
			self.exc =data.exc--兑换次数
		end
		if data.buy then
			self.buy =data.buy--购买次数
		end


    end
end
