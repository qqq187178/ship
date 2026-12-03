acZqjlVo=activityVo:new()

function acZqjlVo:new()
	require "luascript/script/config/gameconfig/zqjlCfg"
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZqjlVo:updateSpecialData(data)
    if data then
    	if data.cfg then
            self.version = data.cfg
            self.acCfg = zqjlCfg["cfg"..data.cfg]
        end
    	
    end
end