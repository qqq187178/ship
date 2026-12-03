acJzxlVo = activityVo:new()

function acJzxlVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJzxlVo:updateSpecialData(data)
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
        self.pool_g1=data.rewardTb.pool_g1
        self.pool_g2=data.rewardTb.pool_g2
        self.pool_g3=data.rewardTb.pool_g3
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
    if data.jz1 then
        self.jz1=data.jz1
    end
    if data.jz2 then
        self.jz2=data.jz2
    end
    if data.jz3 then
        self.jz3=data.jz3
    end
    if data.jz4 then
        self.jz4=data.jz4
    end
    if data.task then
        self.task=data.task
    end
end