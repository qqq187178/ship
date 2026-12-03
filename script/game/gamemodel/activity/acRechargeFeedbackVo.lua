acRechargeFeedbackVo=activityVo:new()

function acRechargeFeedbackVo:updateSpecialData(data)
    if data.rechargeRewardRadio then
        self.rechargeRewardRadio=data.rechargeRewardRadio
    end
    if data.rechargeCost then
    	self.rechargeCost = data.rechargeCost
    end
    if data.reward then
    	self.reward = data.reward
    end
    if data.money then
    	self.money = data.money
    end
    if data.get then
        self.get = data.get
    end
end