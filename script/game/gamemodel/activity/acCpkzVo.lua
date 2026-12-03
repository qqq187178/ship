acCpkzVo = activityVo:new()

function acCpkzVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	self.drawTb={}
	self.buyNumTb={}
	self.curPayNum=0
	return nc
end

--解析来自服务器的活动配置数据
function acCpkzVo:updateSpecialData(data)
	if data then
		if data.rewardTb then
			self.rewardTb=data.rewardTb
			local len=SizeOfTable(self.rewardTb)
			self.maxPayNum=self.rewardTb[len].rechargeNum
		end
		if data.appear then
			self.appear=data.appear
		end
		if data.shopList then
			self.shopList=data.shopList
		end
		if data.charge then
			self.drawTb=data.charge
		end
		if data.gem then
			self.curPayNum=data.gem
		end
		if data.shop then
			self.buyNumTb=data.shop
		end
	end
end