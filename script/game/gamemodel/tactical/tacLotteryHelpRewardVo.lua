--战术组件协助探宝奖励
tacLotteryHelpRewardVo={}
function tacLotteryHelpRewardVo:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function tacLotteryHelpRewardVo:initWithData(id,data)
	if data then
		self.id = id
		self.step = data[1]--第几段探宝
	    self.ts = data[2]--奖励发放时间
	    --data[3]获得的奖励（服务端的格式）
	    self.reward = data[4]--{tac={{exp=100,index=1},{r1=10,index=2}}},--获得奖励
	    self.taskInfo = data[5]
	    self.name = data[6] or ""
	end
end

function tacLotteryHelpRewardVo:getId()
	return self.id
end

function tacLotteryHelpRewardVo:getReward()
	return tacticalVoApi:getHelpReward()
end

function tacLotteryHelpRewardVo:IsExpired()
	if self.ts and self.ts + 86400 * 3 > base.serverTime then
		return false
	end
	return true
end

function tacLotteryHelpRewardVo:getTaskQuality()
	if self.taskInfo then
		return tacticalVoApi:getTaskQualityByTankNum(self.taskInfo[2])
	end
	return 1
end

function tacLotteryHelpRewardVo:getTs()
	return self.ts
end

function tacLotteryHelpRewardVo:getHelpedUserName()
	return self.name
end


