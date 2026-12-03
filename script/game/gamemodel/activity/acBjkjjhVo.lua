acBjkjjhVo = activityVo:new()

function acBjkjjhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/kjjhCfg"
    return nc
end

function acBjkjjhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = kjjhCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

		local maxItemKey = 5 -- 当前活动道具key对应的最大值
		for i = 1, maxItemKey, 1 do -- 活动道具信息
			if data["k"..i] then
				self["k"..i] = data["k"..i]
			end
			if self["k"..i] == nil then
				self["k"..i] = 0
			end
		end

        if data.shop then -- 商店信息
            self.shop = data.shop
        end

        if data.bag then -- 礼包购买记录
            self.buyRecord = data.bag
        end

        if data.sumGems then -- 累计充值的数量
            self.totalGem = data.sumGems
        end

        if data.charge then -- 累充奖励领取信息
            self.charge = data.charge
        end
        
        if data.task then -- 普通任务数据
            self.task = data.task
        end
    end
end
