acJpblVo=activityVo:new()
function acJpblVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJpblVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acJpblVo")
        
        if data.rewardTb and data.rewardTb.exchangeItem then -- 兑换道具
            self.exchangeItem = data.rewardTb.exchangeItem
        end
        if(self.exchangeItem==nil)then self.exchangeItem={0} end

        if data.rewardTb and data.rewardTb.bigReward then -- 大奖
            self.bigReward = data.rewardTb.bigReward
        end
        if(self.bigReward==nil)then self.bigReward={0} end

        if data.rewardTb and data.rewardTb.pool then -- 奖池
            self.pool = data.rewardTb.pool[1]
        end
        if(self.pool==nil)then self.pool={0} end

        if data and data.l then --已抽取格子的位置
            self.l = data.l
        end
        if(self.l==nil)then self.l={0} end

        if data and data.itemNeed then --需求表
            self.itemNeed = data.itemNeed
        end
        if(self.itemNeed==nil)then self.itemNeed={0} end
    end
end

function acJpblVo:resetData()
    self.v = 0
end