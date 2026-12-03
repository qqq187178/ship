acJszlgVo=activityVo:new()
function acJszlgVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	require "luascript/script/config/gameconfig/jszlgCfg"
	return nc
end

function acJszlgVo:updateSpecialData(data)
	if data~=nil then
		if data.cfg then
            self.version = data.cfg
            self.acCfg = jszlgCfg["cfg"..data.cfg]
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

		-- 每日任务
		if data.dailytask then
			self.dailytask = data.dailytask
		end

		-- 成就任务
		if data.task then
			self.achTask = data.task
		end

		-- 武器组装的信息
		if data.unlock then
			self.unlock = data.unlock
		end

		-- 已经获得的图纸信息
		if data.propUnlock then
			self.propUnlock = data.propUnlock
		end

		-- 图鉴界面的相关组装数据
		if data.list then
			self.list = data.list
		end
    end
end