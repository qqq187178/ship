acStxdVo=activityVo:new()
function acStxdVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/stxdCfg"
	return nc
end

function acStxdVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
            self.version = data.cfg
            self.acCfg = stxdCfg["cfg"..data.cfg]
			self.appear = self.acCfg.version
		end

		-- 道具信息
		local maxItemKey = 2 -- 当前道具key对应的最大值，目前最大的是p2
		for i = 1, maxItemKey, 1 do
			if data["s"..i] then
				self["s"..i] = data["s"..i]
			end
			if self["s"..i] == nil then
				self["s"..i] = 0
			end
		end

		-- 自己杂货铺的分享码
		if data.code then
			self.shareCode = data.code
		end

		-- 集市的刷新次数
		if data.rnum then
			self.refreshNum = data.rnum
		end

		-- 零点刷新时间戳标识
		if data.wt then
			self.wt = data.wt
		end

		-- 当前零件出售价格
		if data.price then
			self.price = data.price
		end
		
		-- 任务
		if data.task then
			self.task = data.task
		end

		-- 自己在别人的店售卖的记录
		if data.pkinfo then
			self.pkinfo = data.pkinfo
		end

		-- 商店都买数据
		if data.shop then
			self.shopBuyTimes = data.shop
		end

		-- 当前消耗的代币数量
		if data.costlog then
			self.costCoin = data.costlog
		end
    end
end