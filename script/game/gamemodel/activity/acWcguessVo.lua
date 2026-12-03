acWcguessVo=activityVo:new()

function acWcguessVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.item={p={p3349=1}}
	self.itemId=3349
	return nc
end

function acWcguessVo:updateSpecialData(data)
	if data.slog then
		self.slog = data.slog--商店购买次数
	end
	if data.se then
		self.se = data.se--投注数据
	end
	if data.r then
		self.r = data.r--各赛程领取奖励记录
	end
	if data.gt then
            self.gt = data.gt--猜对次数
      end
	if data.id then
	    self.id = data.id--球票id
	end
	if data.con then
		self.con=data.con
	end
	if data.stage then
		self.stage=data.stage--投注时间
	end
	if data.ratio then
		self.ratio=data.ratio--1钻石=ratio的球票
	end
	if data.reward and data.reward.guess then
		self.guess=data.reward.guess
            self.shop=data.reward.shop
	end
      if data.minMoney then
         self.minMoney=data.minMoney
      end

    if data.slog then
    	self.slog=data.slog
    end
    if data.gt then
    	self.gt=data.gt
    end
    if data.time then
    	self.time=data.time
    end
    if data.winteam then
    	self.winteam=data.winteam
    end
end