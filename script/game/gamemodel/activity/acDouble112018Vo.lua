acDouble112018Vo = activityVo:new()

function acDouble112018Vo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.charge=0
	self.ugm=0
	self.ubg1=0
	self.ubg2=0
	self.cbg1=0
	self.cbg2=0
	self.aPoint=0
	self.ugm1=0
	return nc
end

function acDouble112018Vo:updateSpecialData(data)
	if data.cfg then
		self.version =data.cfg
	end
	
	if data.st then
		self.st =tonumber(data.st)
	end
	if data.et then
		self.et =tonumber(data.et)
	end
	if data.func then --tab表内 位置ID 与 相应的平台
		self.funcTb =data.func
	end

	if data.t then
		self.lastTime =data.t
	end
	if data.buyShop then--tab表内 打折购买信息
		self.buyShopTb =data.buyShop
	end
	if self.buyShopTb ==nil then
		self.buyShopTb ={}
	end
	if self.buyShopNumsTb ==nil then
		self.buyShopNumsTb ={}
	end
	if data.buyshop then --所有商店所有物品购买的次数
		self.buyShopNumsTb = data.buyshop 
	end
	-- if data.shop then
	-- 	self.shopPanicedNums =data.shop
	-- end
	if self.shopPanicedNums ==nil then
		self.shopPanicedNums ={}
	end

	if self.shopItemTb ==nil then
		self.shopItemTb ={}
	end

	if data.shopItems then --tab表内 抢购信息   --卖场列表（）：配件卖场，坦克卖场，将领卖场，经验书卖场，异星卖场，超级武器卖场,将领装备，攻击道具
		self.shopItemTb =data.shopItems
	end

	if data.timeShow then--tab表内 抢购开始时间 结束时间
		self.timeShowTb=data.timeShow
	end
	if data.refNum then --tab表内 按开始时间 循环抢购商店对应的ID位置
		self.loopIdTb=data.refNum
	end

	if self.switchTab ==nil then
		self.switchTab ={0,0,0,0,0,0,0,0}
	end

	if self.panicedTab==nil then --玩家当前时间内 已抢购的列表
		self.panicedTab={}
	end
	if data.qg then
		self.panicedTab=data.qg
	end
	if self.panicedNumsTab ==nil then
		self.panicedNumsTab={}
	end

	if self.scratchTb==nil then --刮奖Tab表
		self.scratchTb={}
	end
	if data.dg then
		self.scratchTb =data.dg
	end

	if data.dgems then --最近一次刮奖金币数量 
		self.lastScratchGold =data.dgems
	end
	if data.dgem then --dgem={'t10'=100}, -- 最近一次抽奖
		self.nearScratchGold = data.dgem
	end
	if self.nearScratchGold ==nil then
		self.nearScratchGold ={}
	end
	
	if self.scratchTimeTb ==nil then
		self.scratchTimeTb = {}
	end
	if data.gg then
		self.scratchTimeTb=data.gg
	end

	if self.iconTb ==nil then
		self.iconTb ={}
	end

	if self.chatSillValue ==nil then --广播的阀值 0 未开启 1 上架前预先广播 2 上架后已广播  只对自己广播
		self.chatSillValue =0
		local zeroTime=G_getWeeTs(base.serverTime)
		if math.floor(((base.serverTime - zeroTime)%3600)/60) <54 then
			self.chatSillValue =1 
		end
	end
	
	if data.recharge then
		self.rechargeTb=data.recharge --充值金额分档
	end
	if data.rechargeBack then
		self.rechargeBackTb=data.rechargeBack --充值获得的红包个数
	end
	if data.rechargeGet then
		self.rechargeGetTb=data.rechargeGet --充值获得的红包总额
	end
	if data.consume then
		self.consumeTb=data.consume --消费金额分档
	end
	if data.consumeBack then
		self.consumeBackTb=data.consumeBack --消费获得的红包个数
	end
	if data.consumeGet then
		self.consumeGetTb=data.consumeGet --消费返还代金券价值
	end

	if data.ugm then
		self.ugm=data.ugm --已消耗的钻石
	end
	if data.ubg1 then
		self.ubg1=data.ubg1 --已发送消耗钻石第一档次数
	end
	if data.ubg2 then
		self.ubg2=data.ubg2 --已发送消耗钻石第二档次数
	end
	if data.charge then
		self.charge=data.charge --总充值
	end
	if data.cbg1 then
		self.cbg1=data.cbg1 --领取充值第一档代金红包次数
	end
	if data.cbg2 then
		self.cbg2=data.cbg2 --领取充值第二档代金红包次数
	end

	if data.rate then
		self.rate=data.rate
	end

	--------add new ------

	if data.rebateStep then
		self.rebateStep=data.rebateStep-- 军团返钻档位
	end

	if data.rebateRate then
		self.rebateRate=data.rebateRate-- 返钻比
	end

	if data.aPoint then
		self.aPoint=data.aPoint
	end
	if data.ugm1 then
		self.ugm1=data.ugm1
	end

end