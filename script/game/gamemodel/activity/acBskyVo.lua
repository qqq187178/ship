acBskyVo=activityVo:new()

function acBskyVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/bskyCfg"
	return nc
end

function acBskyVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
            self.version = data.cfg
            self.acCfg = bskyCfg["cfg"..data.cfg]
			self.appear = self.acCfg.version
		end

		-- 已获得的属性列表,数组  [sid,属性数值,兑换奖池（后端记录用）]
		if data.property then
			self.property = data.property
		end

		-- 锁定列表，哈希表
		if data.lock then
			self.lock = data.lock
		end

		-- 是否领取免费奖励 false:未领取 true :已领取
		if data.ifreward~=nil then
			self.ifreward = data.ifreward
		end

		-- 剩余抽奖次数
		if data.restTimes~=nil then
			self.lastNum=data.restTimes or self.acCfg.drawLimit
		end

    end
end