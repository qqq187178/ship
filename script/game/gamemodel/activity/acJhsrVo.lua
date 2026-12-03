acJhsrVo = activityVo:new()

function acJhsrVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.gems=0
    return nc
end

--解析来自服务器的活动配置数据
function acJhsrVo:updateSpecialData(data)
	if data.cfg then
		self.version = data.cfg
	end
	if data.taskList then
		self.taskList = data.taskList
	end

	if data.shopList then
		self.shopList = data.shopList
	end

	if data.shop1 then
		self.shop1 = data.shop1
	end
	if data.shop2 then
		self.shop2 = data.shop2
	end
	if data.jhsr_a1 then
		self.jhsr_a1 = data.jhsr_a1
	end
	if data.luck then
		self.luck = data.luck
	end
	if data.times then
		self.times = data.times
	end
	if data.task then
		self.task = data.task
	end

	if data.gemCost then
		self.gemCost=data.gemCost
	end
	if data.useNum then
		self.useNum=data.useNum
	end
	if data.openNeed then
		self.openNeed=data.openNeed
	end

	if data.gems then
		self.gems=data.gems
	end
end