acRechargeFeedbackVoApi = {}

function acRechargeFeedbackVoApi:getAcVo()
	return activityVoApi:getActivityVo("rechargeFeedback")
end

function acRechargeFeedbackVoApi:canReward()
	local vo = self:getAcVo()
	if vo.get==nil and playerVoApi:getBuygems()>0 then
		return true
	end
	return false
end

function acRechargeFeedbackVoApi:addMoney()
	local acVo = self:getAcVo()
	activityVoApi:updateShowState(acVo)
	acVo.stateChanged = true -- 强制更新数据
end

function acRechargeFeedbackVoApi:getMoney()
	local vo = self:getAcVo()
	return vo.money
end

function acRechargeFeedbackVoApi:getCost()
	local vo = self:getAcVo()
	return vo.rechargeCost
end

function acRechargeFeedbackVoApi:getReward()
	local vo = self:getAcVo()
	return vo.reward.r
end

function acRechargeFeedbackVoApi:getDiscount()
	local vo = self:getAcVo();
	return vo.rechargeRewardRadio
end



