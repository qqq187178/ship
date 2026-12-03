acKxdlljVo=activityVo:new()
function acKxdlljVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/kxdlljCfg"
	return nc
end

function acKxdlljVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
            self.version = data.cfg
            self.acCfg = kxdlljCfg["cfg"..data.cfg]
		end
		
		-- 上次领取时间戳
		if data.last then
            self.last=data.last
		end
		
		-- 已领取可选奖励 0未领
		if data.r then
            self.r=data.r
		end

		-- 已领取奖励进度
		if data.p then
            self.p=data.p
		end

    end
end