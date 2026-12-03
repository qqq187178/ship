acSilentHunterVo=activityVo:new()

function acSilentHunterVo:updateSpecialData(data)
	if data.t then -- 当天的临晨时间戳跨天清除数据
    	self.lastTime=data.t
    end

    if data.tk then
        self.tk = data.tk
    end

    if data.sell then
        self.sell = data.sell
    end

    if data.taskFlashList then
        self.taskFlashList = data.taskFlashList
    end

    if data.charge then
        local info=data.charge
        if info.t then
            self.drawEdNum=info.t
        end
        if info.g then
            self.payGoldNum=info.g
        end
    end

    if data.accCharge then
    	local info=data.accCharge
    	if info.reward and info.reward.reward then
    		self.reward1=info.reward.reward
            self.flash1=info.reward.flash
    	end
    	if info.limit then
    		self.limit=info.limit
    	end
    	if info.recharge then
    		self.recharge=info.recharge
    	end
    end

    if data.limitSell then
    	local info=data.limitSell
    	if info.goods and info.goods.reward then
    		self.goods=info.goods.reward
            self.flash2=info.goods.flash
    	end
    	if info.cost then
    		self.cost=info.cost
    	end
    	if info.buylimit then
    		self.buylimit=info.buylimit
    	end
    	if info.price then
    		self.price=info.price
    	end
    end

    if data.taskList then
    	self.taskList = data.taskList
    end 
end