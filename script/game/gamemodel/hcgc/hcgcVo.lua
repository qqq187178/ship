chapterTaskVo={}
function chapterTaskVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function chapterTaskVo:initWithData(data)
	self.progress = tonumber(data[1])
	self.rewardGetFlag = tonumber(data[2])
end

function chapterTaskVo:getProgress()
	return self.progress
end

--是否已领取奖励
function chapterTaskVo:isGetReward()
	if self.rewardGetFlag == 1 then
		return true
	end
	return false
end

function chapterTaskVo:resetProgress(newValue)
	self.progress = newValue
end

