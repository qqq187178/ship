acQyhdVo=activityVo:new()
function acQyhdVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acQyhdVo:updateSpecialData(data)
    if data~=nil then
		if data.cfg then
			self.version = data.cfg
            require "luascript/script/config/gameconfig/qyhdCfg"
			self.acCfg = qyhdCfg["cfg"..data.cfg]
		end
		if data.choose then
			self.selected = data.choose
		end
    end
end