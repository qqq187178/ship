acLzjsVo=activityVo:new()
function acLzjsVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/lzjsCfg"
	return nc
end

function acLzjsVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
            self.version = data.cfg
            self.acCfg = lzjsCfg["cfg"..data.cfg]
			self.appear = self.acCfg.version
		end

		-- 自己的礼包购买数据
		if data.sl then
			self.giftBuyRecord = data.sl
		end

		-- 道具信息
		local maxItemKey = 9 -- 当前道具key对应的最大值，目前最大的是p6
		for i = 1, maxItemKey, 1 do
			if data["p"..i] then
				self["p"..i] = data["p"..i]
			end
			if self["p"..i] == nil then
				self["p"..i] = 0
			end
		end

		-- 当前自己的贡献进度
		if data.p then
			self.personalScore = data.p
		end

		-- 自己的军团奖励领取状态
		if data.sg then
			self.personalGetInfo = data.sg
		end

		-- 军团数据
		if data.adata then
			self.adata = data.adata
		end

		-- 每个活动阶段的数据
		if data.rlist then
			self.stageInfo = data.rlist
		end

		-- 任务数据
		if data.task then
			self.task = data.task
		end
    end
end