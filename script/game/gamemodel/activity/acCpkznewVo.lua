acCpkznewVo=activityVo:new()
function acCpkznewVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acCpkznewVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acCpkznewVo")

        if data.rewardTb and data.rewardTb.gift then --type=1指消费，type=2指充值
            self.gift = data.rewardTb.gift
        end

        if data.rewardTb and data.rewardTb.shopList then --商店
            self.shopList = data.rewardTb.shopList
        end
        
        ------------------------------------------

        if data.shop then ---商店购买次数记录---下标对应商品id
            self.shop = data.shop
        end

        if data.gem then ----累计充值
            self.gem = data.gem
        end

        if data.co then ---累计消费
            self.co = data.co
        end

        if data.cost then ---累计消费奖励领取记录
            self.cost = data.cost
        end

        if data.charge then ---累计充值领取记录
            self.charge = data.charge
        end
    end
end

function acCpkznewVo:resetData()
    self.v = 0
end