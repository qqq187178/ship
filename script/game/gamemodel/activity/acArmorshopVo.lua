acArmorshopVo = activityVo:new()

function acArmorshopVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据
function acArmorshopVo:updateSpecialData(data)
	if data.gem then
		self.gem=data.gem--累计充值钻石
	end
	if data.zk then
		self.zk=data.zk--折扣券数量
	end
	if data.shop1 then
		self.shop1=data.shop1--抵扣商店
	end
	if data.shop2 then
		self.shop2=data.shop2-------折扣商店
	end
	if data.dk then
		self.dk=data.dk--抵扣钻石数
	end
	if data.backRate then
		self.backRate=data.backRate--充值送比例
	end
	if data.rechargeNum then
		self.rechargeNum=data.rechargeNum--返还折扣券需要充值
	end
	if data.discountRate then
		self.discountRate=data.discountRate--折扣券折扣比例（即四折券=0.4，五折券=0.5）
	end
	if data.discountLimit then
		self.discountLimit=data.discountLimit--折扣券次数限制
	end
	
end
