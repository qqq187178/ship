acSmpmVo = activityVo:new()

function acSmpmVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    

	require "luascript/script/config/gameconfig/smpmCfg"
    return nc
end

function acSmpmVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
			self.version =data.cfg
		    self.acCfg=smpmCfg["cfg"..self.version]
		end

        if data.rk then
            self.rk=data.rk
        end
        if data.pm then
            self.pm=data.pm
        end
        if data.rank then
            self.rank=data.rank
        end
        if data.my then
            self.my=data.my
        end
        if data.buy then
            self.buy=data.buy
        end
        if data.first then
            self.first=data.first
        end

    end
end
