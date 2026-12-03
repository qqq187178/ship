acMjcsVo=activityVo:new()

function acMjcsVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/mjcsCfg"
	return nc
end

function acMjcsVo:updateSpecialData(data)
	if data then
        if data.cfg then
			self.acCfg = mjcsCfg["cfg"..data.cfg]
			if self.acCfg.version then
				self.version = self.acCfg.version
			end

			if self.acCfg.activeType then
				self.tab2Version = self.acCfg.activeType
			end
		end
		if data.gb then -- 充值任务 [0, -- 充值数量  0 -- 领取奖励]
			self.gb = data.gb
		end
		if data.task then -- 普通任务
			self.task = data.task
		end
		if data.dl2 then -- 登录任务 [0, -- 累计登录次数  0 -- 累计领奖次数]
			self.loginDay = data.dl2
		end
		if data.shop then -- 商店
			self.shop = data.shop
		end

	end
end


function acMjcsVo:initRefresh()
    self.needRefresh = true -- 跨天需要刷新
    self.refresh = false --循环刷新，非一次性
    self.refreshTs = G_getWeeTs(base.serverTime)+86400 -- 刷新时间
end