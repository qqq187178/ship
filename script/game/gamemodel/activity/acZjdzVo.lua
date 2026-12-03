acZjdzVo = activityVo:new()

function acZjdzVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据
function acZjdzVo:updateSpecialData(data)
	if data.s then--积分
		self.s=data.s
	end
	if data.r then--排行榜奖励是否领取
		self.r=data.r
	end
	if data.nums then--可抽奖次数
		self.nums=data.nums
	end
	if data.gems then--金币数
		self.gems=data.gems
	end
	if data.sign then--单次充值获得次数
		self.sign=data.sign
	end
	if data.more then--累计充值获得次数
		self.more=data.more
	end
	if data.rewardTb then
		self.itemNeed=data.rewardTb.itemNeed
		self.rank=data.rewardTb.rank
		self.showList=data.rewardTb.showList
	end
	if data.rechargeNum then
		self.rechargeNum=data.rechargeNum
	end
	if data.ranklist then
		self.ranklist=data.ranklist
		self.currank=-1
		for k,v in pairs(data.ranklist) do
			if tonumber(v.zoneid)==tonumber(base.curZoneID) and tonumber(v.uid)==playerVoApi:getUid() then
				self.currank=k
			end
		end
	end
	if data.section then
		self.section=data.section
	end
	if data.rechargeNum then
		self.rechargeNum=data.rechargeNum
	end
	if data.lotteryNum then
		self.lotteryNum=data.lotteryNum
	end
	if data.rLimit then
		self.rLimit=data.rLimit
	end
end