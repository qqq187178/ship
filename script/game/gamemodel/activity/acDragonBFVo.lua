acDragonBFVo=activityVo:new()

function acDragonBFVo:updateSpecialData(data)
    if data.m  then
    	self.mData = data.m
    end

    ---多余充值金额
    if data.g then
    	self.buy = tonumber(data.g)
    end
    
    --多余消费金额
    if data.cg then
    	self.cost = tonumber(data.cg)
    end

    -- a 充值  b 消费  c 攻打矿点  d 攻打关卡
    if data.show then
        self.show=data.show
    end

	if data.getMaterial then
		self.getMaterial=data.getMaterial
	end

	if data.exchange then
		self.exchange = data.exchange
	end
end
