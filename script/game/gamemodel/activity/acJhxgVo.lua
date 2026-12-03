acJhxgVo = activityVo:new()

function acJhxgVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acJhxgVo:updateSpecialData(data)
	if data.ch then
		self.ch = data.ch
	end
	if data.en then
		self.en = data.en
	end
	if data.q then
		self.q = data.q
	end
	if data.energyBack then
		self.energyBack = data.energyBack
	end
	if data.rechargeNum then
		self.rechargeNum = data.rechargeNum
	end
	if data.useNum then
		self.useNum = data.useNum
	end
	if data.rewardTb then
		self.shopList = data.rewardTb.shopList
	end
	if data.s then
		self.s = data.s
	end
	if data.gt then
		self.gt=data.gt --":0,钻石刷新商店次数
	end
end