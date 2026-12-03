acLxxfVo=activityVo:new()
function acLxxfVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLxxfVo:updateSpecialData(data)
    if data~=nil then
        print_r(data,"acLxxfVo")
        
        if data.supply then -- 补签钻石数
            self.supply = data.supply
        end
        
        if data.rewardTb  then -- 奖励
            self.rewardTb = data.rewardTb
        end

        if data.dayInfo then -- 每日消费进度
            self.dayInfo = data.dayInfo
        end

        if data.giftlog then --奖励领取状态
            self.giftlog = data.giftlog
        end

        if data.count then --已补签次数
            self.count = data.count
        end

        if data.rewardType then --配置类型
            self.rewardType = data.rewardType
        end
    end
end

function acLxxfVo:resetData()
    self.v = 0
end