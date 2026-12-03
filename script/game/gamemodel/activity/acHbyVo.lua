acHbyVo=activityVo:new()
function acHbyVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acHbyVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/hbyCfg"
            self.acCfg = hbyCfg[data.cfg]
            self.version= self.acCfg.version
        end
        
        if data.get then--抢购状态1为已领取{第1天第1次是否抢到，第1天第2次是否抢到，第2天第1次是否抢到，第2天第2次是否抢到，...}
            self.status = data.get
        end

        if data.sr then--各个红包已被抢购数量
            self.grabedTb = data.sr
        end
    end
end