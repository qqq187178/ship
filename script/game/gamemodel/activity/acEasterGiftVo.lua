acEasterGiftVo=activityVo:new()

function acEasterGiftVo:updateSpecialData(data)
	if data.reward then
		self.reward = data.reward
	end

	if data.cfg then
		self.version = data.cfg
	end

    if data.r1  then
        self.r1 = data.r1--nil  可以领取   2 已经领取
    end
    
    if data.r2  then
        self.r2 = data.r2--nil 不能领取； 1 可以领取； 2   已经领取；  
    end
end