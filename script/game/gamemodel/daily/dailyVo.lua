dailyVo={}
function dailyVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dailyVo:initWithData(id,freeNum,num,award,cost,time,level,award2,award3)
	self.id=id
	self.freeNum=freeNum
	self.num=num
	self.award=award
	self.cost=cost
	self.time=time
	self.level = level
    self.award2 = award2
	--self.awardPool=awardPool
	self.award3 = award3
end

function dailyVo:updateData(freeNum,award,cost,level,award2,award3)
	self.freeNum=freeNum
	self.award=award
	self.cost=cost
	self.level = level
    self.award2 = award2
    self.award3 = award3
end