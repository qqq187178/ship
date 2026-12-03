acFlyskillVo = activityVo:new()

function acFlyskillVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFlyskillVo:updateSpecialData(data)
	if data~=nil then
        print_r(data,"acFlyskillVo")

        if data.cost1 then -- 单抽花费
            self.cost1 = data.cost1
        end

        if data.cost2 then -- 多抽花费
            self.cost2 = data.cost2
        end

        if data.t then
            self.t = data.t
        end

        if data.lightNum then
            self.lightNum = data.lightNum
        end

        if data.rewardTb and data.rewardTb.pool1 then --普通奖池
            self.pool1 = data.rewardTb.pool1
        end

        if data.rewardTb and data.rewardTb.pool2 then --大奖奖池
            self.pool2 = data.rewardTb.pool2
        end

        if data.rewardTb and data.rewardTb.shopList then --商店
            self.shopList = data.rewardTb.shopList
        end
        --------------------------------

        if data.l1 then -- 点亮灯的数据，下标即是灯的下标
            self.l1 = data.l1
        end

        if data.flyskill_a1 then --道具数据
            self.flyskill_a1 = data.flyskill_a1
        end

        if data.shop then ---商店
            self.shop = data.shop
        end
    end
end