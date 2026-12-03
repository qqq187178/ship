acZbbkVo = activityVo:new()

function acZbbkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zbbkCfg"
    return nc
end

function acZbbkVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zbbkCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end
        
		local maxItemKey = 2
		for i = 1, maxItemKey, 1 do -- 活动道具信息
			if data["p"..i] then
				self["p"..i] = data["p"..i]
			end
			if self["p"..i] == nil then
				self["p"..i] = 0
			end
		end

        if data.gems then -- 充值钻石数量
            self.chargeNum = data.gems
        end

        if data.pbt then -- 抽奖券购买次数
            self.buyNum = data.pbt
        end

        if data.point then -- 大奖保底进度
            self.point = data.point
        end

        if data.pr then -- 已经领取的兑换卷奖励次数 [string(id)] = 次数
            self.pr = data.pr
        end

        if data.shopList then -- 商店购买次数
            self.shopList = data.shopList
        end

        if data.freenum then -- 剩余的免费抽奖次数
            self.freenum = data.freenum
        end

        if data.numlist then -- 限量触发宝库的剩余数量
            self.leftNumTb = data.numlist
        end
    end
end