--战术组件我协助其他人探宝
tacLotteryHelpSbVo={}
function tacLotteryHelpSbVo:new()
    local nc={
	}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function tacLotteryHelpSbVo:initWithData(data)
	if data then
		self.taskId = data[1]--"3000539_2077265300",//协助的任务id
        self.uId = data[2]--"3000539",//协助的uid
        self.name = data[3]--"peter",//协助的玩家名
        self.taskInfo = data[4]--
        -- [//协助的任务配置
        --     12,//完美条件下标 perfectList下面的
        --     1100//执行该任务需要的派出的船数量
        -- ],
        self.tId = data[5]--"a10084",//协助时派出的船
        self.tNum = data[6]--275,//船的数量
        self.st = data[7]--2077265300,//任务发起时间
        self.et = data[8]--2077272500,//任务结束时间
        self.re = data[9]--
        -- [//协助任务奖励发放记录
        --     1,//1 已发放 0未发放
        --     0,
        --     0,
        --     0
        -- ]
	end
end

function tacLotteryHelpSbVo:getName()
    return self.name
end

function tacLotteryHelpSbVo:getTaskQuality()
    if self.taskInfo then
        return tacticalVoApi:getTaskQualityByTankNum(self.taskInfo[2])
    end
    return 1
end

--获得下一次发放奖励时间
function tacLotteryHelpSbVo:getNextRewardTs()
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



