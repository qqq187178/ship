acQghdVo=activityVo:new()
function acQghdVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acQghdVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/qghdCfg"
            self.acCfg = qghdCfg[data.cfg]
            self.version=self.acCfg.version
        end
        if data.b then--抢购状态{{第1天购买次数,第1天领取次数},{第2天购买次数,第2天领取次数},{第3天购买次数,第3天领取次数}}
            self.status = data.b
        end
    end
end