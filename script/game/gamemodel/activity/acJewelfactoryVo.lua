acJewelfactoryVo = activityVo:new()

function acJewelfactoryVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJewelfactoryVo:updateSpecialData(data)
	if data.cost1 then
		self.cost1=data.cost1
	end
	if data.cost2 then
		self.cost2=data.cost2
	end
	if data.s then
		self.myNum=data.s
	end
	if data.r then
		self.isDraw=(data.r==1)
	end
	if data.rLimit then
		self.rLimit=data.rLimit
	end
	if data.section then
		self.section=data.section
	end
	if data.color then
		self.color=data.color
	end
	if data.colorNeed then
		self.colorNeed=data.colorNeed
	end
	if data.rewardTb then
		self.rankReward=data.rewardTb.rank
		self.pool1=data.rewardTb.pool1
		self.pool2=data.rewardTb.pool2
	end
	if data.ranklist then
		self.ranklist=data.ranklist
	end
	if data.isact then
		self.isact=data.isact
	end
end