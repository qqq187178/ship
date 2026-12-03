acDouble112019Vo = activityVo:new()

function acDouble112019Vo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.charge=0
	return nc
end

function acDouble112019Vo:updateSpecialData(data)
	if data.cfg then
		self.cfg=data.cfg
		require "luascript/script/config/gameconfig/double112019Cfg"
	    local cfg=double112019Cfg["cfg"..self.cfg]
	    if cfg then
		    self.version = cfg.version
		end
		self.acCfg = cfg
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
	if data.appear then --2021新版换皮开关
		self.appear =data.appear
		if self.appear == 2 then
			self.switchTab ={0,0,0,0,0,0,0,0,0,0}
		elseif self.appear == 3 then
			self.switchTab ={0,0,0,0,0,0,0,0,0}
		end
	end
	if data.needCost then 
		self.needCost =data.needCost
	end
	if self.spendGem == nil then
		self.spendGem = 0
	end
	if data.spendGem then 
		self.spendGem =data.spendGem
	end
	if data.selectdg then 
		self.selectdg =data.selectdg
	end
	if data.chooseType then 
		self.chooseType =data.chooseType
	end
	if data.chargeList then 
		self.chargeList =data.chargeList
	end
	if data.chargeTaskList then 
		self.chargeTaskList =data.chargeTaskList
	end
	if data.chargeTaskList == nil then 
		self.chargeTaskList ={0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
	end

	--卖场配置
	if data.buyShop then--tab表内 打折购买信息
		self.buyShopTb =data.buyShop
	end
	if self.buyShopTb ==nil then
		self.buyShopTb ={}
	end
	--卖场购买数据
	if data.buyshop1 then --所有商店所有物品购买的次数
		self.buyShopNumsTb = data.buyshop1 
	end
	if self.buyShopNumsTb ==nil then
		self.buyShopNumsTb ={}
	end
	
	if data.shop then
		self.shopPanicedNums =data.shop
	end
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
	-- if data.refNum then --tab表内 按开始时间 循环抢购商店对应的ID位置
	-- 	self.loopIdTb=data.refNum
	-- end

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

	if data.dgem then --dgem={'t10'=100}, -- 最近一次抽奖
		self.nearScratchGold = data.dgem
	end
	if self.nearScratchGold ==nil then
		self.nearScratchGold ={}
	end
	
	-- if self.scratchTimeTb ==nil then
	-- 	self.scratchTimeTb = {}
	-- end
	-- if data.gg then
	-- 	self.scratchTimeTb=data.gg
	-- end

	-- if self.iconTb ==nil then
	-- 	self.iconTb ={}
	-- end

	if self.chatSillValue ==nil then --广播的阀值 0 未开启 1 上架前预先广播 2 上架后已广播  只对自己广播
		self.chatSillValue =0
		local zeroTime=G_getWeeTs(base.serverTime)
		if math.floor(((base.serverTime - zeroTime)%3600)/60) <54 then
			self.chatSillValue =1 
		end
	end
	----------
	if data.quick then
		self.ln = data.quick.ln--剩余数量
		self.msItemId=data.quick.item
		self.msflag=data.quick.flag--0未购买 1已购买
	end
	if data.sg then
		self.sg=data.sg
	end
	------------
	-- if data.recharge then
	-- 	self.rechargeTb=data.recharge --充值金额分档
	-- end
	-- if data.rechargeBack then
	-- 	self.rechargeBackTb=data.rechargeBack --充值获得的红包个数
	-- end
	-- if data.rechargeGet then
	-- 	self.rechargeGetTb=data.rechargeGet --充值获得的红包总额
	-- end
	-- if data.consume then
	-- 	self.consumeTb=data.consume --消费金额分档
	-- end
	-- if data.consumeBack then
	-- 	self.consumeBackTb=data.consumeBack --消费获得的红包个数
	-- end
	-- if data.consumeGet then
	-- 	self.consumeGetTb=data.consumeGet --消费返还代金券价值
	-- end

	-- if data.ugm then
	-- 	self.ugm=data.ugm --已消耗的钻石
	-- end
	-- if data.ubg1 then
	-- 	self.ubg1=data.ubg1 --已发送消耗钻石第一档次数
	-- end
	-- if data.ubg2 then
	-- 	self.ubg2=data.ubg2 --已发送消耗钻石第二档次数
	-- end
	if data.charge then
		self.charge=data.charge --总充值
	end
	if self.charge == nil then
		self.charge = 0
	end

	-- if data.cbg1 then
	-- 	self.cbg1=data.cbg1 --领取充值第一档代金红包次数
	-- end
	-- if data.cbg2 then
	-- 	self.cbg2=data.cbg2 --领取充值第二档代金红包次数
	-- end

	if data.rate then
		self.rate=data.rate
	end

	if data.quickShow then
		self.quickShow=data.quickShow
	end

    -------------------前端配置，acDouble112019Dialog有处理---------------------
    -- 特别礼包时效（单位：秒），不同礼包类型时效不同
    if data.spTime then
    	self.spTime = data.spTime
    end
    --特殊礼包配置
    if data.spGift then
    	self.spGift = data.spGift
    end

    
    --每充值x钻石可发送1个分享礼包
	if data.needRecharge then
		self.needRecharge = data.needRecharge
	end
	--每个分享礼包存在时间（单位：秒）
	if data.shareTime then
        self.shareTime = data.shareTime
    end
    --每个分享礼包可领取次数
    if data.getNum then
	    self.getNum = data.getNum
	end
    --每日可领取分享礼包次数上限
    if data.getLimit then
	    self.getLimit = data.getLimit
	end
	if data.shareGift then
		self.shareGift = data.shareGift
	end
	-------------------数据---------------------
	--特殊礼包数据{礼包出现的次数,当前抽礼包概率,对应的是配置里spGift的group的key,{礼包的第一个类型，礼包的第二个类型，生效时间点，商店id}}
	if data.spbag then
		self.spbag = data.spbag
	end
	if self.spbag == nil then
		self.spbag = {}
	end

	--分享礼包次数
	if data.stimes then
		self.shareNum = data.stimes
	end
	if self.shareNum == nil then
		self.shareNum = 0
	end
	--当前领取分享礼包的次数
	if data.gtimes then
		self.getShareNum = data.gtimes
	end
	if self.getShareNum == nil then
		self.getShareNum = 0
	end
	--最近一次领取分享礼包的时间戳
	if data.t then
		self.getShareTs = data.t
	end
    --军团分享礼包列表{{123,2000595,"sharername",1613466084,{2000595,"getname","i1"}},}格式{礼包ID,分享者uid,分享者名字，军团ID，军团名字，礼包分享时间，{{领取玩家Uid,领取玩家名字,礼包配置id}}}
	if data.alist then
		self.shareList = data.alist
	end
	-- 隐藏排行榜自己姓名的标志
	if data.hide then
		self.hideSelfInfo = data.hide
	end
	-- 自己的消费数量
	if data.gems then
		self.gems = data.gems
	end
	-- 排行奖励领取的标识
	if data.rankr then
		self.rankr = data.rankr
	end
	-- 鱼跃龙门给的代金券金额（只能给第二个页签的tableview里面的道具用）
	if data.a1 then
		self.p1 = data.a1
	end
end