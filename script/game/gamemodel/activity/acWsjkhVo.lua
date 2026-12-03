acWsjkhVo = activityVo:new()

function acWsjkhVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	self.itemNumTb={}
	self.tabInfoTb={}
	self.tab2_info={}
	self.totalPayNum=0
	self.drawEdPayNum=0
	self.drawEdNum=0
	self.itemTb={{wsjkh={wsjkh_a1=1}},{wsjkh={wsjkh_a2=1}},{wsjkh={wsjkh_a3=1}},{wsjkh={wsjkh_a4=1}}}
	return nc
end

--解析来自服务器的活动配置数据
function acWsjkhVo:updateSpecialData(data)
	if data.cfg then
		self.version=data.cfg
	end
	if data.appear then
		self.appear=data.appear
	end
	if data.buyLimit then
		self.drawLimit=data.buyLimit--领取奖励上线
	end
	if data.gems then
		self.totalPayNum=data.gems--累计充值的金币数
	end
	if data.bn then
		self.drawEdNum=data.bn--已经购买次数
	end
	if data.cn then
		self.drawEdPayNum=data.cn--已经领取充值奖励次数
	end
	if data.section then
		self.section=data.section
	end
	if data.rewardTb then
		if data.rewardTb.recharge1 then
			self.tab1_ItemTb1=data.rewardTb.recharge1--礼包内容
		end
		if data.rewardTb.recharge2 then
			self.tab1_ItemTb2=data.rewardTb.recharge2--累计充值达到X钻时奖励（循环）
		end
		if data.rewardTb.gift then
			self.boxRewardTb=data.rewardTb.gift--糖果积分奖励
		end
		if data.rewardTb.pool then--投放糖果奖池
			self.pool=data.rewardTb.pool
		end
		if data.rewardTb.fbreward then
			self.fbreward=data.rewardTb.fbreward
		end
		if data.rewardTb.rank then
			self.rankReward=data.rewardTb.rank
		end
	end
	if data.rechargeNum then
		self.needCost=data.rechargeNum--充值额度
	end
	if data.cost then
		self.buyCostNum=data.cost--礼包价格
	end

	--tab2
	-- self.boxNumTb={100,300,600,900,1300,2000}
	-- self.curNum=600
	-- self.boxStateTb={0,1,0,0,0}
	-- self.itemNumTb={10,0,20,99}
	-- self.tab2_info={{"a1",9999},{"a1",9999},{"a1",9999},{"a1",9999},{"a1",9999}}

	if data.mrank then
		self.tab2_info=data.mrank
	end

	if data.wsjkh_a1 then
		self.itemNumTb[1]=data.wsjkh_a1
	end
	if data.wsjkh_a2 then
		self.itemNumTb[2]=data.wsjkh_a2
	end
	if data.wsjkh_a3 then
		self.itemNumTb[3]=data.wsjkh_a3
	end
	if data.wsjkh_a4 then
		self.itemNumTb[4]=data.wsjkh_a4
	end
	if data.ngjl then
		self.boxStateTb=data.ngjl---南瓜奖励  0 未领取 1 已领取
	end
	if data.supportNeed then
		self.boxNumTb=data.supportNeed--糖果积分需求
	end
	if data.ascore then
		self.curNum=data.ascore
	end

	--tab3 
	--排名，军团旗帜,军团名，人数，积分
	-- self.tabInfoTb={{1,2,"juntuan",20,9000},{2,1,"juntufdgfdgan2",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800},{2,1,"df",10,800}}
	-- self.hasReward=true--能否领取奖励
	if data.rk then
		self.rk=data.rk--0未领取军团积分排行榜奖励 1已领取
	end

	if data.section then
		self.section=data.section
	end
	if data.arank then
		self.tabInfoTb=data.arank--军团旗帜,军团名，人数，积分
	end
	if data.currank then
		self.currank=data.currank--军团排名
	end
end