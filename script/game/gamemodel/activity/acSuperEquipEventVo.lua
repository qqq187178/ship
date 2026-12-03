acSuperEquipEventVo=activityVo:new()

function acSuperEquipEventVo:updateSpecialData(data)
	if data.sv then
		self.sv = data.sv
	end
	if data.reward then
		self.reward = data.reward
	end

    if data.r1  then
        self.r1 = data.r1--nil  可以领取   2 已经领取
    end
    
    if data.r2  then
        self.r2 = data.r2--nil 不能领取； 1 可以领取； 2   已经领取；  
    end

    if data.f then
    	self.f = data.f
    end
end