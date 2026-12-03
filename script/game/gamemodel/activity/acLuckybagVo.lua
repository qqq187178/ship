acLuckybagVo = activityVo:new()

function acLuckybagVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    
    return nc
end

function acLuckybagVo:updateSpecialData(data)
    if data.cfg then
        self.version=data.cfg
    end
    if data.appear then
        self.appear=data.appear
    end
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
		self.pool1=data.rewardTb.pool.luckybag_a1
		self.pool2=data.rewardTb.pool.luckybag_a2
		self.pool3=data.rewardTb.pool.luckybag_a3
	end
	if data.task then
		self.task=data.task
	end
    if data.luck then
    	self.luck=data.luck
    end
    if data.supportNeed then
    	self.supportNeed=data.supportNeed
    end
    if data.maxLuck then
    	self.maxLuck=data.maxLuck
    end
    if data.luckybag_a1 then
    	self.luckybag_a1=data.luckybag_a1
    end
    if data.luckybag_a2 then
    	self.luckybag_a2=data.luckybag_a2
    end
    if data.luckybag_a3 then
    	self.luckybag_a3=data.luckybag_a3
    end
end