acZhpVo=activityVo:new()
function acZhpVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	nc.beerBagData = nil

	require "luascript/script/config/gameconfig/zhpCfg"
	return nc
end

function acZhpVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
            self.version = data.cfg
            self.acCfg = zhpCfg["cfg"..data.cfg]
			self.appear = self.acCfg.version
		end

		-- 道具信息
		local maxItemKey = 8 -- 当前道具key对应的最大值，目前最大的是p2
		for i = 1, maxItemKey, 1 do
			if data["z"..i] then
				self["z"..i] = data["z"..i]
			end
			if self["z"..i] == nil then
				self["z"..i] = 0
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
    end
end

function acZhpVo:setBeerBagData(data)
	self.beerBagData = data
end

function acZhpVo:getBeerBagData()
	return self.beerBagData
end