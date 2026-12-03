acSnowmanVo = activityVo:new()

function acSnowmanVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据
function acSnowmanVo:updateSpecialData(data)
	if data.cfg and data.cfg > 0 then
		self.version = 2
	end
	if self.version == nil then
		self.version = 1
	end
	if data.cost1 then
		self.cost1=data.cost1
	end
	if data.cost2 then
		self.cost2=data.cost2
	end
	if data.supportNeed then
		self.supportNeed=data.supportNeed
	end
	if data.shop then
		self.shop=data.shop--商店
	end
	if data.giftrecord then
		self.giftrecord=data.giftrecord--领奖记录
	end
	if data.s then
		self.s=data.s--军团积分
	end
	if data.rewardTb then
		self.showList=data.rewardTb.showList
		self.shopList=data.rewardTb.shopList
		self.gift=data.rewardTb.gift
	end
	if data.man then
		self.manTb=data.man
	end
	if data.mul then
		self.mul = data.mul
	end
end