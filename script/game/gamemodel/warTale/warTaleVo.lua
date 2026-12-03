warTaleVo={}

function warTaleVo:new(sid)
	local nc={
		pCoin = 0,
		sCoin = 0,
		pShopBuyNum = {},
		sShopPBuyNum = {},
		shopRefreshTime = 0,
		clearNum = 0,
		tankArraying = {},
		rankList = {},
		yRankList = {},
		lNum = 0,
		lNumTask = 0,
		stuTimes = 0,
		stuID1 = 1,
		stuID2 = 1,
		stuCD = 0,
		point = 0,
		tree = {{},{},{},{}},
		skill = {},
		cards = {},
		props = {},
		subRewardTb = {0,0,0,0},
		stuRefreshTime = 0,
		raidTime = 0,
		totalValue = {},
		subPoint = {},
		zgBuyTb = {},
		zkGT = 0,
		zkET = 0,
	}
	setmetatable(nc,self)
	self.__index=self

	return nc
end



function warTaleVo:updateData(data)
	if data.memoir then
		if data.memoir.point then
			self.point = data.memoir.point --传记总分
		end
		if data.memoir.dinfo then
			if data.memoir.dinfo.shop then
				self.pShopList = data.memoir.dinfo.shop --个人商店列表
			end
			if data.memoir.dinfo.buy then
				self.pShopBuyNum = data.memoir.dinfo.buy --个人商店已购买次数
			end
			if data.memoir.dinfo.sp then
				self.drawPool = data.memoir.dinfo.sp --当前奖池
			end
			if data.memoir.dinfo.rfs then
				self.shopRefreshTime = data.memoir.dinfo.rfs --个人商店已刷新次数
			end
			if data.memoir.dinfo.rc then
				self.stuTimes = data.memoir.dinfo.rc --剩余可研究次数
			end
			if data.memoir.dinfo.rfc then
				self.stuRefreshTime = data.memoir.dinfo.rfc --研究刷新次数
			end
			if data.memoir.dinfo.task then
				if data.memoir.dinfo.task.cj then
					self.lNumTask = data.memoir.dinfo.task.cj --任务数据
				end
			end
		end
		if data.memoir.cards then
			self.cards = data.memoir.cards --卡片
		end
		if data.memoir.props then
			self.props = data.memoir.props --道具
		end
		if data.memoir.pcost then
			self.pCoin = data.memoir.pcost
		end
		if data.memoir.scost then
			self.sCoin = data.memoir.scost
		end
		if data.memoir.info then
			if data.memoir.info.b then
				self.zgBuyTb = data.memoir.info.b --直购礼包购买次数
			end
			if data.memoir.info.det then
				self.zkET = data.memoir.info.det --周卡结束时间
			end
			if data.memoir.info.drt then
				self.zkGT = data.memoir.info.drt --周卡领奖的时间戳
			end
			if data.memoir.info.treep then
				self.subPoint = data.memoir.info.treep --各子传记分数
			end
			if data.memoir.info.attr then
				self.totalValue = data.memoir.info.attr --属性总和
			end
			if data.memoir.info.xy then
				self.xyItem = data.memoir.info.xy --心愿单内容
			end
			if data.memoir.info.fc then
				self.raidTime = data.memoir.info.fc --扫荡次数
			end
			if data.memoir.info.grap then
				self.sShopPBuyNum = data.memoir.info.grap --服务器商店个人已购买次数
			else
				self.sShopPBuyNum = {}
			end
			if data.memoir.info.l then
				self.lNum = data.memoir.info.l --本周抽奖次数
			end
			if data.memoir.info.rcid then
				self.stuID2 = data.memoir.info.rcid --本次研究ID2
			end
			if data.memoir.info.rcpool then
				self.stuID1 = data.memoir.info.rcpool --本次研究ID1
			end
			if data.memoir.info.rccd then
				self.stuCD = data.memoir.info.rccd --研究cd
			end
			if data.memoir.info.tree then
				self.tree = data.memoir.info.tree --解锁情况
			end
			if data.memoir.info.skill then
				self.skill = data.memoir.info.skill --技能激活情况
			end
			if data.memoir.info.xy then
				self.xyList = data.memoir.info.xy --心愿单内容
			end
			if data.memoir.info.r then
				self.subRewardTb = data.memoir.info.r --子传记奖励领取情况
			end
		end
		if data.memoir.stage then 
			self.stage = data.memoir.stage[2] --训练营
			self.clearNum = data.memoir.stage[1] --上周通关数量
		end
		if data.memoir.sercfg then
			self.sercfg = data.memoir.sercfg
		end
		if data.memoir.perfect then
			self.perfect = data.memoir.perfect
		end
	end

	if data.ServerShop then
		self.sShopList = data.ServerShop[1] --服务器商店列表
		self.sShopTBuyNum = data.ServerShop[2] --服务器商店总已购买次数
	end
end

function warTaleVo:updateRankData(data)
	if data.ranklist then
		self.rankList = data.ranklist --[1]uid [2]点数 [3]时间 [4]玩家ID
	end
	if data.yranklist then
		self.yRankList = data.yranklist --[1]uid [2]点数 [3]时间 [4]玩家ID
	end
end