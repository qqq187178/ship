acShootVo = activityVo:new()

function acShootVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acShootVo:updateSpecialData(data)
    print_r(data,"acShootVo")
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
        self.colorPool = data.rewardTb.colorPool
        if(data.rewardTb.colorPool[1]==1)then
            self.pool1=data.rewardTb.pool1
            self.pool2=data.rewardTb.pool2
            self.pool3=data.rewardTb.pool3
        else
            self.pool1=data.rewardTb.pool2
            self.pool2=data.rewardTb.pool3
            self.pool3=data.rewardTb.pool4
        end
	end
    if data.score then
        self.score=data.score
    end
    if data.cost1 then
        self.cost1=data.cost1
    end
    if data.cost2 then
        self.cost2=data.cost2
    end
    if data.s1 then
        self.s1=data.s1
    end
    if data.s2 then
        self.s2=data.s2
    end
    if data.s3 then
        self.s3=data.s3
    end
    if data.s4 then
        self.s4=data.s4
    end
    if data.s5 then
        self.s5=data.s5
    end
    if data.task then
        self.task=data.task
    end

    if data.t then
        self.t=data.t
    end
end