acThanksgivingVo = activityVo:new()

function acThanksgivingVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	self.curRechargeNum=0
	self.eatNum=0
	self.payDrawNum1=0
	self.payDrawNum2=0
	self.a1=0
	self.a2=0
	self.a3=0
	self.boxStateTb={1,1,1,1,1,1,1,1,1,1,1}
	return nc
end

--解析来自服务器的活动配置数据
function acThanksgivingVo:updateSpecialData(data)
	if data.supportNeed then
		self.supportNeed=data.supportNeed--积分需求
	end
	if data.rechargeNum then
		self.rechargeNum=data.rechargeNum--充值额度
	end
	if data.rewardTb then
		self.candyGet=data.rewardTb.candyGet--
		self.exchange1=data.rewardTb.exchange1--兑换1
		self.exchange2=data.rewardTb.exchange2--兑换2
		self.gift=data.rewardTb.gift--积分奖励
		self.recharge1=data.rewardTb.recharge1--单次充值达到X钻时奖励
		self.recharge2=data.rewardTb.recharge2--累计充值达到X钻时奖励
		self.poolTb=data.rewardTb.pool
	end
	if data.cost then
		self.curRechargeNum=data.cost--当前充值数
	end
	if data.grade then
		self.eatNum=data.grade--
	end
	if data.support then
		self.boxStateTb=data.support--
	end
	if data.thank_a1 then
		self.a1=data.thank_a1--
	end
	if data.thank_a2 then
		self.a2=data.thank_a2--
	end
	if data.thank_a3 then
		self.a3=data.thank_a3--
	end
	if data.single then
		self.payDrawNum1=data.single--
	end
	if data.more then
		self.payDrawNum2=data.more--
	end

end