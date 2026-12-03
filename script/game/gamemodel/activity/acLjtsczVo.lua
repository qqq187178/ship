acLjtsczVo=activityVo:new()
function acLjtsczVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLjtsczVo:updateSpecialData(data)
    if data~=nil then
        -- print_r(data,"acLjtsczVo")
        
        if data.rewardTb and data.rewardTb.bigGift then -- 累计充值的大奖
            self.bigGift = data.rewardTb.bigGift
        end
        
        if data.rewardTb and data.rewardTb.dailyGift then -- 每日充值奖励
            self.dailyGift = data.rewardTb.dailyGift
        end

        if data.rewardTb and data.rewardTb.shopList then -- 商店
            self.shopList = data.rewardTb.shopList
        end

        if data.rechargeNum then -- 每日充值额度
            self.rechargeNum = data.rechargeNum
        end

        if data.buyNeed then -- 购买需要充值天数
            self.buyNeed = data.buyNeed
        end

        if data.bigNeed then -- 大奖需要充值天数（累计天数）
            self.bigNeed = data.bigNeed
        end
        -------------------------------------------
        if data.biglog then -- 大奖是否领取
            self.biglog = data.biglog
        end

        if data.buynum then -- 已购买次数
            self.buynum = data.buynum
        end

        if data.dayInfo then -- 每天充值详情
            self.dayInfo = data.dayInfo
        end

        if data.giftlog then -- 每日奖励状态
            self.giftlog = data.giftlog
        end
    end
end

function acLjtsczVo:resetData()
    self.v = 0
end