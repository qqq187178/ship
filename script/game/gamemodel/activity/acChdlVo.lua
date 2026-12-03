acChdlVo = activityVo:new()

function acChdlVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

--解析来自服务器的活动配置数据
function acChdlVo:updateSpecialData(data)
	if data.discount then
		self.zheNum = data.discount
	end
	if data.groupA then
		self.groupA = data.groupA
	end
	if data.groupB then
		self.groupB = data.groupB
	end
	if data.groupC then
		self.groupC = data.groupC
	end

	if data.exchangeNum1 and data.exchangeNum2 and data.exchangeNum3 then
		self.exchangeNumTb={data.exchangeNum1,data.exchangeNum2,data.exchangeNum3}
	end

	if data.q then
		self.tickNum = data.q---兑换券
	end

	if data.A then
		self.A=data.A
	end

	if data.B then
		self.B=data.B
	end

	if data.C then
		self.C=data.C
	end

	if data.ticketNeed then
		self.ticketNeed=data.ticketNeed
	end

	if data.exCost then
		self.exCost=data.exCost
	end

	if data.exUpNum then
		self.exUpNum=data.exUpNum
	end

	if data.upValue then
		self.upValue=data.upValue
	end

	if data.upLimit then
		self.upLimit=data.upLimit
	end

	if data.rewardTb then
		self.rewardTb=data.rewardTb
	end

	if data.gaizao then
		self.gaizao=data.gaizao
	end

	if data.cost1 then
		self.cost1=data.cost1
	end

	if data.cost2 then
		self.cost2=data.cost2
	end

	if data.lotteryNum then
		self.lotteryNum=data.lotteryNum
	end

	-- if data.gaizao then
	-- 	self.gaizao=data.gaizao
	-- end

	-- if data.gaizao then
	-- 	self.gaizao=data.gaizao
	-- end

end