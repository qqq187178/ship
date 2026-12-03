acGdxyVo=activityVo:new()
function acGdxyVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/gdxyCfg"
	return nc
end

function acGdxyVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
			self.cfg = data.cfg
			self.version = data.cfg
            self.acCfg = gdxyCfg["cfg"..data.cfg]
			self.appear = self.acCfg.version
		end

		-- 道具信息
		local maxItemKey = 2 -- 当前道具key对应的最大值，目前最大的是p2
		for i = 1, maxItemKey, 1 do
			if data["p"..i] then
				self["p"..i] = data["p"..i]
			end
			if self["p"..i] == nil then
				self["p"..i] = 0
			end
		end

		-- 任务
		if data.task then
			self.task = data.task
		end
		
		-- 进度奖励
		if data.c then
			self.c = data.c
		end

		-- 选择的奖励
		if data.l then
			self.l = data.l
		end
    end
end