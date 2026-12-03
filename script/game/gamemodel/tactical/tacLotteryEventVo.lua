--战术组件探宝事件信息
tacLotteryEventVo={}
function tacLotteryEventVo:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end


function tacLotteryEventVo:initWithData(data)
	if data then
		self.uid = tonumber(data.uid)
		self.id= data.id
	    self.ts = tonumber(data.updated_at)--生成时间
	    self.params = data.params--参数
	    self.taskInfo = data.taskinfo--任务信息{完美匹配id,需要部队数量}
	end
end

function tacLotteryEventVo:getTaskQuality()
	if self.taskInfo then
		return tacticalVoApi:getTaskQualityByTankNum(self.taskInfo[2])
	end
	return nil
end

function tacLotteryEventVo:getTs()
	return self.ts
end

function tacLotteryEventVo:getType()
	return self.params[1]
end

function tacLotteryEventVo:getName()
	if self.params[2] then
		return self.params[2]
	end
	return ""
end




