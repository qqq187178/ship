acLabordayVo = activityVo:new()

function acLabordayVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据
function acLabordayVo:updateSpecialData(data)
	if data.upRate then
		self.upRate=data.upRate
	end
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
		self.gift=data.rewardTb.gift
		self.shopList=data.rewardTb.shopList
	end
	if data.task then
		self.task=data.task
	end
	if data.shop then
		self.shop=data.shop
	end
	if data.sr then
		self.sr=data.sr
	end
	if data.s then
		self.s=data.s
	end
	if data.cfg then
		self.cfg=data.cfg
	end
end