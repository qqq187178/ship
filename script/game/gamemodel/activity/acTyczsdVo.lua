acTyczsdVo=activityVo:new()
function acTyczsdVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acTyczsdVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acTyczsdVo")

        if data.rewardTb and data.rewardTb.shopList then --出售商店（needNum：需求出售券数量）
            self.shopList = data.rewardTb.shopList
        end

        if data.rechargeNum then ---累计充值X钻可以获得一张出售券
            self.rechargeNum = data.rechargeNum
        end
        ------------------------------------------

        if data.shop then ---购买记录
            self.shop = data.shop
        end

        if data.sq then ---出售券
            self.sq = data.sq
        end

        if data.gems then ---充值钻石数
            self.gems = data.gems
        end
    end
end

function acTyczsdVo:resetData()
    self.v = 0
end