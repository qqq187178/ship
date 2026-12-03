acGerrecallVo=activityVo:new()

function acGerrecallVo:updateSpecialData(data)
	if data.u then
		self.u=data.u-----1流失玩家  2活跃玩家
	end
	if data.levelLimit then
		self.levelLimit=data.levelLimit
	end
	if data.timeLimit then
		self.timeLimit=data.timeLimit--多少天后算流失
	end
	if data.cfg then
		self.cfg=data.cfg
	end
	--------
	if data.gift then
		self.gift=data.gift
	end
	if data.bindGift then
		self.bindGift=data.bindGift
	end
	if data.callList1 then
		self.callList1=data.callList1
	end
	if data.callList2 then
		self.callList2=data.callList2
	end
	if data.returnList then
		self.returnList=data.returnList
	end
	if data.shopList then
		self.shopList=data.shopList
	end
	if data.appear then
		self.appear = data.appear
	end

	------活跃玩家
	if data.hyplayer then
		self.h1=data.hyplayer.h1---召回玩家数量奖励领取状态 0未领取  1已领取
		self.h2=data.hyplayer.h2---召回玩家充值奖励领取状态 0未领取 1已领取
		self.us=data.hyplayer.us or {}---已绑定的玩家数据
		self.gem1=data.hyplayer.gem or 0
		self.ic=data.hyplayer.ic
	end

	----流失玩家
	if data.lsplayer then
		self.lg=data.lsplayer.lg---回归奖励 0未领取 1已领取
		self.r=data.lsplayer.r-- 回归奖励下标
		self.ratio=data.lsplayer.ratio--回归奖励系数
		self.sid=data.lsplayer.sid---商店编号
		self.sh=data.lsplayer.sh---商店购买记录
		self.bind=data.lsplayer.bind--绑定玩家的数据
		self.gem2=data.lsplayer.gem
		self.ch=data.lsplayer.ch--充值奖励领取记录 0未领取 1已领取
		self.bd=data.lsplayer.bd--0未领取绑定奖励 1已领取
		self.nld=data.lsplayer.nld--流失天数

		--优化
		self.loginDays=data.lsplayer.day--累计登陆天数
		self.rewardFlag=data.lsplayer.lg1 or {}--{第n天奖励是否领取，0未领取 1已领取}
	end

end