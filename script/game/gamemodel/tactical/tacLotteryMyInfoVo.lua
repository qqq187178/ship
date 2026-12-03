--战术组件当前玩家的探宝信息
tacLotteryMyInfoVo={}
function tacLotteryMyInfoVo:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function tacLotteryMyInfoVo:initWithData(data)
	if data then
		self.taskId = data[1]--探宝任务id
	    self.tId = data[2]--探宝派遣部队id
	    self.tNum = data[3]--派遣部队数量
	    self.st = data[4]--开始
	    self.et = data[5]--结束
	    self.taskInfo = data[6]--任务信息{完美匹配id,需要部队数量}
	end
end

function tacLotteryMyInfoVo:getTaskId()
	return self.taskId
end

function tacLotteryMyInfoVo:getShipId()
	return self.tId
end

function tacLotteryMyInfoVo:getShipNum()
	return self.tNum
end

function tacLotteryMyInfoVo:getTaskInfo()
	return self.taskInfo
end

function tacLotteryMyInfoVo:getTaskQuality()
	if self.taskInfo then
		return tacticalVoApi:getTaskQualityByTankNum(self.taskInfo[2])
	end
	return nil
end

function tacLotteryMyInfoVo:IsExpired()
	if self.st and self.et and base.serverTime >= self.st and base.serverTime <= self.et then
		return false
	end
	return true
end

function tacLotteryMyInfoVo:getCd()
	if self:IsExpired() == false then
		return GetTimeStrForFleetSlot(self.et-base.serverTime)
	end
	return 0
end

function tacLotteryMyInfoVo:getCdTs()
	if self:IsExpired() == false then
		return self.et-base.serverTime
	end
	return 0
end

--获得下一次发放奖励时间
function tacLotteryMyInfoVo:getNextRewardTs()
	local num = tacticalVoApi:getSettleNum()
    local settleTime = tacticalVoApi:getSettleTime()
    local ts
    for i=1,num do
        ts = self.st + i * settleTime
        if base.serverTime < ts then
            return ts
        end
    end
    return ts
end



