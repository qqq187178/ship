acZzftVo = activityVo:new()

function acZzftVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zzftCfg"
    return nc
end

function acZzftVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zzftCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        self.maxAreaNum = 25 -- 整张图需要的拼图块数

		local maxItemKey = 2 -- 当前活动道具key对应的最大值
		for i = 1, maxItemKey, 1 do -- 活动道具信息
			if data["z"..i] then
				self["z"..i] = data["z"..i]
			end
			if self["z"..i] == nil then
				self["z"..i] = 0
			end
		end

        if data.v then -- 累计充值的钻石数
            self.totalC = data.v
        end

        if data.aid then -- 当前选择的飞艇类型
            self.aid = data.aid
        end

        if data.pl then -- 拼图点亮的数据
            self.pl = data.pl
        end

        if data.ra then -- 已经领过奖励的区域
            self.ra = data.ra
        end

        if data.sp then -- 商店信息
            self.shop = data.sp
        end

        if data.p then -- 商店积分
            -- if self.version and self.version == 1 then
            self.z2 = data.p
            -- end
        end

        if data.tr then -- 任务数据
            self.task = data.tr
        end

    end
end
