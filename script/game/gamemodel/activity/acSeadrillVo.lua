acSeadrillVo = activityVo:new()

function acSeadrillVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSeadrillVo:updateSpecialData(data)
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
        self.showList=data.rewardTb.showList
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
    if data.task then
        self.task=data.task
    end
end