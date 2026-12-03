acLighttowerVo=activityVo:new()
function acLighttowerVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLighttowerVo:updateSpecialData(data)
    if data~=nil then
    	if data.cfg then
    		require "luascript/script/config/gameconfig/lighttowerCfg"
    		self.version=data.cfg
    		local cfg = lighttowerCfg["cfg"..self.version]
    		self.allReward=cfg.allReward
			self.specialReward=cfg.specialReward
            self.changedTask=cfg.changedTask
            self.recharge=cfg.recharge
            self.discount=cfg.discount
    	end
        if data.tw then
            self.taInfoTb=data.tw.r
            self.tkInfo=data.tw.tk
            self.perNum=data.tw.pg
        end
        if data.allserveratt then
            self.allServerNum=data.allserveratt
        end
        if data.totalAtt then
            self.totalAtt=data.totalAtt
        end
        if data.currDay then
            self.todayNum=data.currDay
        end
        if data.sh then
            self.shopInfo=data.sh
        end
    end
end